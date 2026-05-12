#!/bin/bash

# Install system dependencies (requires sudo)
echo "Installing Python virtual environment package..."
sudo apt install python3-venv -y

# Create virtual environment
echo "Creating virtual environment..."
python3 -m venv venv

# Activate virtual environment
echo "Activating virtual environment..."
source venv/bin/activate

# Install Django
echo "Installing Django..."
pip install -r requirements.txt

# Create Django project
echo "Creating Django project..."
django-admin startproject myproject .

# Make manage.py executable
chmod +x manage.py

echo "Django project created successfully!"
echo "To activate the virtual environment in the future, run: source venv/bin/activate"
echo "To start the development server, run: python manage.py runserver"
