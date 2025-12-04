# ⚡ VoltTribe | Serverless Electric Mobility Platform

![AWS](https://img.shields.io/badge/AWS-232F3E?style=for-the-badge&logo=amazon-aws&logoColor=white)
![Terraform](https://img.shields.io/badge/terraform-%235835CC.svg?style=for-the-badge&logo=terraform&logoColor=white)
![Python](https://img.shields.io/badge/python-3670A0?style=for-the-badge&logo=python&logoColor=ffdd54)
![React](https://img.shields.io/badge/react-%2320232a.svg?style=for-the-badge&logo=react&logoColor=%2361DAFB)

**VoltTribe** is a futuristic dashboard for electric vehicle monitoring, built as a Full-Stack Serverless Application on AWS.

The project demonstrates a **Cloud-Native** approach to web development, moving away from manual configuration ("ClickOps") to fully automated **Infrastructure as Code (IaC)** using Terraform.

🔗 **[Live Demo Link Here](https://d472jhuh7sp9r.cloudfront.net/)** 

---

## 🏗 Architecture

The infrastructure allows for infinite scaling with zero idle costs.

![Architecture Diagram](./architecture diagram.png)

1.  **Frontend:** Hosted on **Amazon S3** and distributed globally via **AWS CloudFront** (CDN) for low latency and HTTPS security.
2.  **Backend:** An **AWS Lambda** function (Python 3.12) serves as the API logic layer.
3.  **Database:** **Amazon DynamoDB** (NoSQL) stores real-time visitor metrics using atomic counters.
4.  **Security:** IAM Roles follow the Principle of Least Privilege. CORS is handled at the Function URL level.

---

## 🛠 Infrastructure as Code (Terraform)

I migrated the initial manual build to **Terraform** to ensure reproducibility and eliminate configuration drift.

### Key Resources Provisioned:
* `aws_s3_bucket`: Static website hosting with blocked public access (managed via Policy).
* `aws_cloudfront_distribution`: Enforces HTTPS and handles caching policies.
* `aws_dynamodb_table`: On-demand capacity mode for cost optimization.
* `aws_lambda_function`: Automatically zips and uploads the Python payload.

---

## 🚀 How to Deploy

**Prerequisites:**
* Terraform installed
* AWS CLI configured with appropriate credentials

**Steps:**
1.  Clone the repository
2.  Navigate to the infrastructure folder:
    ```bash
    cd terraform
    ```
3.  Initialize and Apply:
    ```bash
    terraform init
    terraform apply
    ```
4.  Upload the frontend assets to the newly created S3 bucket.

---

## 🧠 Challenges & Solutions

* **CORS Conflict:** Faced "Multiple Allow-Origin Headers" error when both Lambda code and Terraform configuration were trying to handle CORS. *Solution: Offloaded CORS management entirely to the Terraform Function URL configuration.*
* **Data Serialization:** DynamoDB returns `Decimal` types which Python's JSON encoder rejects. *Solution: Implemented a custom `DecimalEncoder` class in the Lambda function.*
* **Secure Access:** Migrated from Client-Side AWS SDK (which exposed keys) to a proxied Serverless API architecture.

---

### Author
**Santosh Birajdar**
Aspiring Cloud Engineer | [LinkedIn Profile](https://www.linkedin.com/in/santoshbirajdar02/)
