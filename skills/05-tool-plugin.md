# Skill: Tool & Plugin Layer
# AI Engineering Layer 5 of 7

## Purpose

The Tool & Plugin layer extends agent capabilities beyond language generation into
real-world actions: querying databases, calling APIs, sending emails, reading calendars,
executing calculations, and triggering business processes.

A tool is a function an agent can decide to call. A plugin is a collection of related
tools. This layer makes the difference between an AI that *talks about* doing things
and one that *actually does* them.

---

## Azure Services

| Service | Role | When to Use |
|---------|------|-------------|
| **Azure Functions** | Serverless tool execution (C# .NET 8) | All tools in POC; recommended for demo too |
| **Azure API Management** | Tool endpoint governance, rate limiting, auth | When tools are exposed externally |
| **Azure Logic Apps** | Low-code workflow triggers | When client has existing Logic Apps; or O365 integration |
| **Microsoft Graph API** | Office 365 data (email, calendar, Teams, SharePoint) | Copilot and productivity integrations |
| **Azure SQL / Cosmos DB** | Data lookup tools | When agent needs to query operational data |
| **Azure Key Vault** | Secure storage of tool API credentials | Always for third-party API keys |

---

## Tool Design Principles

### Principle 1 — Single Responsibility
Each tool does exactly one thing. Not "get_customer_data_and_update_record" —
that is two tools: `get_customer_data` and `update_customer_record`.

### Principle 2 — Fail Loudly, Not Silently
Tools must return structured errors the agent can reason about:

```python
# Good
return {"status": "error", "code": "RECORD_NOT_FOUND", "message": "No customer with id=12345"}

# Bad
return None  # Agent has no idea what went wrong
```

### Principle 3 — Idempotent Where Possible
Read operations: always idempotent.
Write operations: design so retry is safe (check-then-write pattern).

### Principle 4 — Schema-First
Define the tool schema before implementation — this is what the LLM sees:

```json
{
  "name": "search_customer_orders",
  "description": "Search for orders placed by a specific customer within a date range.",
  "parameters": {
    "type": "object",
    "properties": {
      "customer_id": {"type": "string", "description": "The customer's unique identifier"},
      "start_date": {"type": "string", "format": "date", "description": "Start of date range (YYYY-MM-DD)"},
      "end_date": {"type": "string", "format": "date", "description": "End of date range (YYYY-MM-DD)"},
      "max_results": {"type": "integer", "default": 10, "description": "Maximum records to return"}
    },
    "required": ["customer_id"]
  }
}
```

---

## Semantic Kernel Plugin Pattern

```python
# agents/tool-engineer/plugins/customer_plugin.py
from semantic_kernel.functions import kernel_function
from typing import Annotated
import httpx
import os

class CustomerPlugin:
    """Plugin for customer data operations."""

    @kernel_function(
        name="search_orders",
        description="Search for orders placed by a specific customer. Returns order history.",
    )
    async def search_orders(
        self,
        customer_id: Annotated[str, "The customer's unique identifier"],
        start_date: Annotated[str, "Start date in YYYY-MM-DD format"] = None,
        max_results: Annotated[int, "Maximum number of results to return"] = 10,
    ) -> str:
        """Returns JSON string of order records."""
        try:
            async with httpx.AsyncClient() as client:
                response = await client.get(
                    f"{os.getenv('ORDERS_API_ENDPOINT')}/orders",
                    params={"customer_id": customer_id, "start_date": start_date, "limit": max_results},
                    headers={"Authorization": f"Bearer {os.getenv('ORDERS_API_KEY')}"},
                    timeout=10.0,
                )
                response.raise_for_status()
                return response.text
        except httpx.TimeoutException:
            return '{"status": "error", "code": "TIMEOUT", "message": "Order API did not respond in time"}'
        except httpx.HTTPStatusError as e:
            return f'{{"status": "error", "code": "HTTP_{e.response.status_code}", "message": "{str(e)}"}}'

    @kernel_function(
        name="get_customer_profile",
        description="Retrieve the profile and contact information for a customer.",
    )
    async def get_customer_profile(
        self,
        customer_id: Annotated[str, "The customer's unique identifier"],
    ) -> str:
        """Returns JSON string of customer profile."""
        # Implementation follows same pattern
        ...
```

Registering the plugin with the kernel:

```python
from agents.tool_engineer.plugins.customer_plugin import CustomerPlugin

kernel.add_plugin(CustomerPlugin(), plugin_name="Customer")
```

---

## Azure Function Tool Pattern (C# .NET 8)

For tools that need more compute, isolated execution, or C# libraries:

```csharp
// tools/CustomerOrdersTool/Functions/SearchOrdersFunction.cs
using Microsoft.Azure.Functions.Worker;
using Microsoft.Azure.Functions.Worker.Http;
using Microsoft.Extensions.Logging;
using System.Net;
using System.Text.Json;

public class SearchOrdersFunction
{
    private readonly ILogger<SearchOrdersFunction> _logger;
    private readonly IOrderService _orderService;

    public SearchOrdersFunction(ILogger<SearchOrdersFunction> logger, IOrderService orderService)
    {
        _logger = logger;
        _orderService = orderService;
    }

    [Function("SearchOrders")]
    public async Task<HttpResponseData> Run(
        [HttpTrigger(AuthorizationLevel.Function, "post", Route = "orders/search")] HttpRequestData req)
    {
        var request = await JsonSerializer.DeserializeAsync<SearchOrdersRequest>(req.Body);

        if (string.IsNullOrEmpty(request?.CustomerId))
        {
            var badRequest = req.CreateResponse(HttpStatusCode.BadRequest);
            await badRequest.WriteStringAsync("""{"error": "customer_id is required"}""");
            return badRequest;
        }

        try
        {
            var orders = await _orderService.SearchAsync(request.CustomerId, request.StartDate, request.MaxResults);
            var response = req.CreateResponse(HttpStatusCode.OK);
            await response.WriteAsJsonAsync(orders);
            return response;
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error searching orders for customer {CustomerId}", request.CustomerId);
            var error = req.CreateResponse(HttpStatusCode.InternalServerError);
            await error.WriteStringAsync("""{"error": "Internal error searching orders"}""");
            return error;
        }
    }
}
```

---

## Tool Retry Pattern

Wrap all external tool calls with retry logic:

```python
# agents/shared/retry.py
import asyncio
from functools import wraps

def with_retry(max_attempts: int = 3, base_delay: float = 1.0):
    def decorator(func):
        @wraps(func)
        async def wrapper(*args, **kwargs):
            for attempt in range(max_attempts):
                try:
                    return await func(*args, **kwargs)
                except Exception as e:
                    if attempt == max_attempts - 1:
                        raise
                    delay = base_delay * (2 ** attempt)  # exponential backoff
                    await asyncio.sleep(delay)
        return wrapper
    return decorator
```

---

## Tool Inventory Template

Maintain a tool manifest for each project:

```markdown
# Tool Inventory — [Project Name]

| Tool Name | Plugin | Description | Auth | Endpoint |
|-----------|--------|-------------|------|----------|
| search_orders | Customer | Find orders by customer | Bearer token | /api/orders/search |
| get_product | Catalog | Look up product details | API key | /api/products/{id} |
| send_summary | Notifications | Email order summary | SMTP | - |
```

---

## Key Risks and Mitigations

| Risk | Mitigation |
|------|-----------|
| Agent calls wrong tool for the task | Write precise tool descriptions; test with adversarial queries |
| Tool API down during demo | Implement mock fallback for every external tool |
| Sensitive data leaking through tool results | Filter PII from tool outputs before returning to agent |
| Runaway tool calling (cost explosion) | Set max_auto_invoke_attempts=5 on Semantic Kernel |
| Write operations performed without confirmation | Require explicit user confirmation step before any state-changing tool |

---

## Checklist — Layer Complete

- [ ] Tool inventory documented with schema for each tool
- [ ] Every tool returns structured JSON (success and error cases)
- [ ] Tools registered as Semantic Kernel plugins
- [ ] Retry logic applied to all external HTTP calls
- [ ] Mock fallbacks exist for all external dependencies
- [ ] Write/mutating tools require explicit confirmation step
- [ ] Tool API credentials stored in Key Vault or `.env` (never in code)
