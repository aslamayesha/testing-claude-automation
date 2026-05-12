from django.shortcuts import render
from django.http import JsonResponse

# Create your views here.

def hello_api(request):
    """Simple API endpoint example"""
    return JsonResponse({
        'message': 'Hello from Django API!',
        'method': request.method,
        'path': request.path
    })
