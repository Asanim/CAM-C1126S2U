#!/bin/bash
set -e

echo "Setting up local GitHub Actions simulation environment..."

# Check if act is installed
if ! command -v act &>/dev/null; then
  echo "The 'act' tool is not installed. Installing..."

  # Check if Go is installed
  if ! command -v go &>/dev/null; then
    echo "Go is not installed. Installing Go first..."

    # Install Go
    GO_VERSION="1.20.5" # Use a recent stable version
    wget https://golang.org/dl/go${GO_VERSION}.linux-amd64.tar.gz
    sudo tar -C /usr/local -xzf go${GO_VERSION}.linux-amd64.tar.gz
    rm go${GO_VERSION}.linux-amd64.tar.gz

    # Set up Go environment variables
    export PATH=$PATH:/usr/local/go/bin
    echo "export PATH=\$PATH:/usr/local/go/bin" >>~/.bashrc
    echo "Go installed successfully!"
  else
    echo "Go is already installed."
  fi

  cd /tmp || exit 1
  git clone https://github.com/nektos/act.git
  cd act/
  make build
  # OR
  go build -ldflags "-X main.version=$(git describe --tags --dirty --always | sed -e 's/^v//')" -o dist/local/act main.go

  # Install the binary to a location in PATH
  sudo cp dist/local/act /usr/local/bin/

  # You can choose one of these installation methods:
  # For Linux:
  # curl https://raw.githubusercontent.com/nektos/act/master/install.sh | sudo bash
  # sudo snap install act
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
