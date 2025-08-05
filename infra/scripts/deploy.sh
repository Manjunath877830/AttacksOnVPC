#### `scripts/`
This directory is for helper scripts, such as deployment wrappers.

*   **`deploy.sh`**: A simple shell script to automate the deployment process.

    ```bash
    #!/bin/bash
    # /AttacksonVPC/scripts/deploy.sh
    
    set -e # Exit immediately if a command exits with a non-zero status.
    
    # --- Variables ---
    ENVIRONMENT=$1
    RESOURCE_GROUP="rg-${ENVIRONMENT}-attackson"
    LOCATION="eastus"
    
    if [ -z "$ENVIRONMENT" ]; then
        echo "Error: Environment not specified. Usage: ./deploy.sh <dev|prod>"
        exit 1
    fi
    
    # --- Deployment ---
    echo "Creating resource group: $RESOURCE_GROUP"
    az group create --name "$RESOURCE_GROUP" --location "$LOCATION" --output none
    
    echo "Deploying Bicep template for environment: $ENVIRONMENT"
    az deployment group create \
      --resource-group "$RESOURCE_GROUP" \
      --template-file ../main.bicep \
      --parameters ../parameters/${ENVIRONMENT}.parameters.json
      
    echo "Deployment complete."

    echo
    echo "Running validation tests..."
    ./test.sh "$ENVIRONMENT"
    
