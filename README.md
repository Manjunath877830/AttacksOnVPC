# /AttacksonVPC/README.md

# AttacksonVPC Infrastructure

This project contains the Bicep code to deploy the "AttacksonVPC" virtual network and its related resources in Azure.

## Prerequisites

- Azure CLI
- Bicep CLI

## Deployment

To deploy the development environment, navigate to the `scripts` directory and run:

```bash
./deploy.sh dev

For production environments, it's best practice to use Infrastructure as Code (IaC) to define your resources. Bicep is Azure's modern language for deploying resources declaratively.