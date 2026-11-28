# nova-mme-multimodal-rag

## Setup and Test

### Step 1: Build the infrastructure

Go to the develop environment:

```bash
cd infra/environments/develop
```

Open `terraform.tfvars` and change `project` to your own name:

```hcl
project = "your-project-name"
```

Then deploy:

```bash
terraform init
terraform plan
terraform apply -auto-approve
```

When the apply finishes, Terraform prints these outputs. You will need them in the next steps:

| Output                   | Used for                                   |
| ------------------------ | ------------------------------------------ |
| `s3_data_source_url`     | Console URL of the data source bucket      |
| `sagemaker_notebook_url` | URL of the SageMaker notebook (JupyterLab) |
| `knowledge_base_id`      | `KNOWLEDGEBASE_ID` in the notebook         |
| `data_source_id`         | `DATA_SOURCE_ID` in the notebook           |
| `region`                 | `REGION` in the notebook                   |

Run `terraform output` at any time to print them again.

### Step 2: Upload the data

Wait until the infrastructure is fully built, then open the `s3_data_source_url` link and upload all files in the `data/` folder to that bucket.

### Step 3: Open the SageMaker notebook

Open the `sagemaker_notebook_url` link from the Terraform outputs.

### Step 4: Add the notebook and set the constants

Upload `code/main.ipynb` to the notebook instance, then update the constants in the second cell with the Terraform outputs:

```python
DATA_SOURCE_ID = "YOUR_DATA_SOURCE_ID"
KNOWLEDGEBASE_ID = "YOUR_KNOWLEDGE_BASE_ID"
REGION = "YOUR_DEPLOYED_INFRA_REGION"
```

> **Note:** the `data_source_id` output has the format `<data_source_id>,<knowledge_base_id>`. Use only the part before the comma for `DATA_SOURCE_ID`.

### Step 5: Run the notebook and verify the result

Run the cells in `main.ipynb` one by one (`Shift + Enter` runs the current cell).

The ingestion job started by `start_ingestion_job` runs asynchronously. Wait for it to complete before running the retrieve cell, otherwise the result will be empty.

With the default query `"A yellow cat"`, `yellow_cat.jpg` should be ranked first:

```text
Ranking top result
Rank 1 (<score>): s3://develop-<project>-s3-document-source-bucket/yellow_cat.jpg
Rank 2 (<score>): s3://...
```

### Step 6: Clean up

```bash
cd infra/environments/develop
terraform destroy
```
