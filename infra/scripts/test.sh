#!/bin/bash

set -e # Exit immediately if a command exits with a non-zero status.

# --- Test Variables ---
ENVIRONMENT=$1

if [ -z "$ENVIRONMENT" ]; then
    echo "Error: Environment not specified for tests. Usage: ./test.sh <dev|prod>"
    exit 1
fi

RESOURCE_GROUP="rg-${ENVIRONMENT}-attackson"
LOCATION="eastus"
VNET_NAME="vnet-${ENVIRONMENT}-attackson"
EXPECTED_VNET_PREFIX="10.0.0.0/16"
SUBNET_NAME="default"
EXPECTED_SUBNET_PREFIX="10.0.1.0/24"
NSG_NAME="nsg-${ENVIRONMENT}-default"

# Helper function for logging test results
_test_case() {
    local name="$1"
    # $? is the exit code of the last command
    if [ "$?" -eq 0 ]; then
        echo "✅ PASSED: $name"
    else
        echo "❌ FAILED: $name"
        exit 1
    fi
}

echo "--- Running Post-Deployment Tests for [$ENVIRONMENT] environment ---"

# Test Case 1: Resource Group Region
echo "Checking Resource Group..."
actual_location=$(az group show --name "$RESOURCE_GROUP" --query "location" -o tsv)
_test_case "Resource Group [$RESOURCE_GROUP] exists and is in region [$LOCATION]"
[[ "$actual_location" == "$LOCATION" ]]
_test_case "Resource Group location matches '$LOCATION'"

# Test Case 2: VNet Creation, Region, and Address Space
echo "Checking Virtual Network..."
actual_vnet_prefix=$(az network vnet show --resource-group "$RESOURCE_GROUP" --name "$VNET_NAME" --query "addressSpace.addressPrefixes[0]" -o tsv)
_test_case "VNet [$VNET_NAME] exists and its address prefix is [$EXPECTED_VNET_PREFIX]"
[[ "$actual_vnet_prefix" == "$EXPECTED_VNET_PREFIX" ]]
_test_case "VNet address prefix matches '$EXPECTED_VNET_PREFIX'"

# Test Case 3: Subnet Creation and Address Space
echo "Checking Subnet..."
actual_subnet_prefix=$(az network vnet subnet show --resource-group "$RESOURCE_GROUP" --vnet-name "$VNET_NAME" --name "$SUBNET_NAME" --query "addressPrefix" -o tsv)
_test_case "Subnet [$SUBNET_NAME] exists and its address prefix is [$EXPECTED_SUBNET_PREFIX]"
[[ "$actual_subnet_prefix" == "$EXPECTED_SUBNET_PREFIX" ]]
_test_case "Subnet address prefix matches '$EXPECTED_SUBNET_PREFIX'"

# Test Case 4: NSG Creation and Association
echo "Checking Network Security Group..."
actual_associated_nsg_id=$(az network vnet subnet show --resource-group "$RESOURCE_GROUP" --vnet-name "$VNET_NAME" --name "$SUBNET_NAME" --query "networkSecurityGroup.id" -o tsv)
_test_case "Subnet [$SUBNET_NAME] has an associated NSG"

expected_nsg_id=$(az network nsg show --resource-group "$RESOURCE_GROUP" --name "$NSG_NAME" --query "id" -o tsv)
_test_case "NSG [$NSG_NAME] exists"
[[ "$actual_associated_nsg_id" == "$expected_nsg_id" ]]
_test_case "Subnet is associated with the correct NSG [$NSG_NAME]"

echo "--- All tests passed successfully! ---"
