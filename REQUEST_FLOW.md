# Django Request-Response Flow

## Complete Flow Diagram

```
Client Request (Browser/API Client)
    ↓
    GET http://127.0.0.1:8000/api/hello/
    ↓
┌─────────────────────────────────────────┐
│ 1. WSGI/ASGI Server                     │
│    (myproject/wsgi.py or asgi.py)       │
│    - Receives HTTP request              │
│    - Converts to Python objects         │
└─────────────────────────────────────────┘
    ↓
┌─────────────────────────────────────────┐
│ 2. Django Middleware Stack              │
│    (myproject/settings.py - MIDDLEWARE) │
│    Executed in ORDER:                   │
│    ├─ SecurityMiddleware                │
│    ├─ SessionMiddleware                 │
│    ├─ CommonMiddleware                  │
│    ├─ CsrfViewMiddleware                │
│    ├─ AuthenticationMiddleware          │
│    ├─ MessageMiddleware                 │
│    └─ XFrameOptionsMiddleware           │
│                                         │
│    Each middleware can:                 │
│    - Modify request                     │
│    - Short-circuit (return response)    │
│    - Process response on way back       │
└─────────────────────────────────────────┘
    ↓
┌─────────────────────────────────────────┐
│ 3. URL Routing (URL Dispatcher)         │
│    (myproject/urls.py)                  │
│                                         │
│    urlpatterns = [                      │
│        path('api/hello/', ...)          │
│    ]                                    │
│                                         │
│    Django matches URL pattern:          │
│    'api/hello/' → views.hello_api       │
└─────────────────────────────────────────┘
    ↓
┌─────────────────────────────────────────┐
│ 4. View Function                         │
│    (myapp/views.py)                     │
│                                         │
│    def hello_api(request):              │
│        return JsonResponse({...})        │
│                                         │
│    View receives HttpRequest object     │
│    - request.method (GET, POST, etc.)   │
│    - request.GET (query parameters)     │
│    - request.POST (form data)           │
│    - request.body (raw data)            │
│    - request.headers                    │
└─────────────────────────────────────────┘
    ↓
┌─────────────────────────────────────────┐
│ 5. Business Logic (Optional)            │
│    - Database queries (models)          │
│    - External API calls                 │
│    - Data processing                    │
│    - Authentication/Authorization      │
└─────────────────────────────────────────┘
    ↓
┌─────────────────────────────────────────┐
│ 6. Response Creation                    │
│    - JsonResponse() for JSON            │
│    - HttpResponse() for HTML/text       │
│    - render() for templates             │
│    - Redirect() for redirects           │
└─────────────────────────────────────────┘
    ↓
┌─────────────────────────────────────────┐
│ 7. Middleware (Reverse Order)          │
│    - Process response on way back       │
│    - Add headers                        │
│    - Modify response                    │
└─────────────────────────────────────────┘
    ↓
┌─────────────────────────────────────────┐
│ 8. WSGI/ASGI Server                     │
│    - Converts Python response to HTTP   │
└─────────────────────────────────────────┘
    ↓
Client Response
    ↓
    HTTP 200 OK
    {
        "message": "Hello from Django API!",
        "method": "GET",
        "path": "/api/hello/"
    }
```

## Step-by-Step Explanation

### Step 1: Request Arrives
- Client sends HTTP request: `GET http://127.0.0.1:8000/api/hello/`
- WSGI/ASGI server receives the request

### Step 2: Middleware Processing (Request Phase)
Middleware runs **before** your view, in the order listed in `settings.py`:

```python
MIDDLEWARE = [
    'django.middleware.security.SecurityMiddleware',      # Security headers
    'django.contrib.sessions.middleware.SessionMiddleware', # Session management
    'django.middleware.common.CommonMiddleware',          # URL normalization
    'django.middleware.csrf.CsrfViewMiddleware',         # CSRF protection
    'django.contrib.auth.middleware.AuthenticationMiddleware', # User auth
    'django.contrib.messages.middleware.MessageMiddleware',   # Messages
    'django.middleware.clickjacking.XFrameOptionsMiddleware', # X-Frame-Options
]
```

**Each middleware can:**
- Modify the request object
- Return a response early (short-circuit)
- Pass request to next middleware

### Step 3: URL Routing
Django's URL dispatcher matches the URL pattern:

```python
# myproject/urls.py
urlpatterns = [
    path('api/hello/', views.hello_api, name='hello_api'),
]
```

**URL Matching Process:**
1. Django strips domain/port: `/api/hello/`
2. Checks each pattern in `urlpatterns`
3. Matches `'api/hello/'` → calls `views.hello_api`
4. If no match → 404 error

### Step 4: View Execution
Your view function receives the request:

```python
# myapp/views.py
def hello_api(request):
    # request is an HttpRequest object
    return JsonResponse({
        'message': 'Hello from Django API!',
        'method': request.method,  # 'GET', 'POST', etc.
        'path': request.path       # '/api/hello/'
    })
```

**Request object contains:**
- `request.method` - HTTP method (GET, POST, PUT, DELETE)
- `request.GET` - Query parameters (?key=value)
- `request.POST` - Form data (POST requests)
- `request.body` - Raw request body
- `request.headers` - HTTP headers
- `request.user` - Authenticated user (if using auth)
- `request.session` - Session data

### Step 5: Business Logic (Optional)
Your view can:
- Query database using models
- Call external APIs
- Process data
- Check permissions

### Step 6: Response Creation
View returns an HttpResponse object:

```python
# Common response types:
JsonResponse({'key': 'value'})      # JSON response
HttpResponse('Hello')               # Plain text
render(request, 'template.html')    # HTML template
redirect('/other-url/')             # Redirect
```

### Step 7: Middleware Processing (Response Phase)
Middleware runs **after** your view, in **reverse order**:
- Can modify response
- Add headers
- Log requests

### Step 8: Response Sent
WSGI/ASGI converts Python response to HTTP and sends to client.

## Example: Complete Request Flow

**Request:**
```http
GET /api/hello/?name=John HTTP/1.1
Host: 127.0.0.1:8000
```

**Flow:**
1. **WSGI receives** → Creates HttpRequest object
2. **SecurityMiddleware** → Adds security headers
3. **SessionMiddleware** → Loads session
4. **CommonMiddleware** → Normalizes URL
5. **URL Router** → Matches `'api/hello/'` → `views.hello_api`
6. **View executes:**
   ```python
   def hello_api(request):
       name = request.GET.get('name', 'Guest')
       return JsonResponse({'greeting': f'Hello {name}!'})
   ```
7. **Response created** → JsonResponse object
8. **Middleware processes response** → Adds headers
9. **WSGI sends** → HTTP response to client

**Response:**
```http
HTTP/1.1 200 OK
Content-Type: application/json

{"greeting": "Hello John!"}
```

## Testing the Flow

You can test the example endpoint:

```bash
# Using curl
curl http://127.0.0.1:8000/api/hello/

# Using browser
# Navigate to: http://127.0.0.1:8000/api/hello/
```

## Key Takeaways

1. **Request flows DOWN through middleware** (before view)
2. **View processes request** and creates response
3. **Response flows UP through middleware** (after view)
4. **URL routing connects URLs to views**
5. **Each middleware can modify request/response or short-circuit**
