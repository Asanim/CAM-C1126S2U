#!/bin/bash
set -e

echo "Setting up local GitHub Actions simulation environment..."

# Check if act is installed
if ! command -v act &>/dev/null; then
    echo "The 'act' tool is not installed. Installing..."

    # You can choose one of these installation methods:
    # For Linux:
    curl https://raw.githubusercontent.com/nektos/act/master/install.sh | sudo bash

    # For Homebrew (macOS or Linux):
    # brew install act

    echo "act installed successfully!"
else
    echo "act is already installed."
fi

# Create a sample GitHub Actions workflow file if it doesn't exist
WORKFLOW_DIR=".github/workflows"
WORKFLOW_FILE="$WORKFLOW_DIR/build_and_test.yml"

if [ ! -f "$WORKFLOW_FILE" ]; then
    echo "Creating sample workflow file: $WORKFLOW_FILE"
    mkdir -p "$WORKFLOW_DIR"

    cat >"$WORKFLOW_FILE" <<'EOF'
name: Build and Test

on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]
  workflow_dispatch:

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Configure CMake
        run: |
          mkdir -p build
          cd build
          cmake ..
      
      - name: Build
        run: |
          cd build
          make
      
      - name: Test
        run: |
          cd build
          ctest --output-on-failure
      
      - name: Package
        run: |
          cd build
          make package_tar
EOF

    echo "Sample workflow created!"
else
    echo "Workflow file already exists: $WORKFLOW_FILE"
fi

# Run the GitHub Actions workflow locally
echo "Running GitHub Actions workflow locally..."
act -j build

# Note: act has limitations and may not perfectly simulate all GitHub Actions features
echo "Simulation complete!"
echo "Note: You might need to customize this simulation for your specific needs."
echo "For more information, visit: https://github.com/nektos/act"
