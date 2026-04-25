# AWS ↔ GCP Multicloud Interconnect

Terraform configuration for AWS–GCP Cross-Cloud Interconnect.

## Important Note

The `hashicorp/aws` provider has no `aws_interconnect` resource yet. The AWS infrastructure (VPC, VGW, DXGW) is fully Terraformable, but creating the Interconnect itself requires the AWS CLI. The GCP side uses the `google-beta` provider with `google_network_connectivity_transport`.

## Structure

```
multicloud-interconnect/
├── aws/
│   ├── main.tf
│   ├── variables.tf
│   └── outputs.tf
├── gcp/
│   ├── main.tf
│   ├── variables.tf
│   └── outputs.tf
└── README.md
```

## Usage

### 1. Deploy AWS infrastructure

```bash
cd aws
terraform init
terraform apply
# Note the dx_gateway_id and aws_account_id outputs
```

### 2. Create the Interconnect (AWS CLI)

```bash
ACTIVATION_KEY=$(aws interconnect create-multicloud-interconnect \
  --provider google-cloud \
  --aws-region us-west-2 \
  --csp-region us-west1 \
  --direct-connect-gateway-id <dx_gateway_id_from_tf_output> \
  --bandwidth BPS_1G \
  --query 'activationKey' \
  --output text)

echo "Activation Key: $ACTIVATION_KEY"
```

### 3. Deploy GCP infrastructure

```bash
cd ../gcp
terraform init
terraform apply \
  -var="gcp_project=<your-project-id>" \
  -var="aws_account_id=<aws_account_id_from_step1>" \
  -var="activation_key=$ACTIVATION_KEY"
```
