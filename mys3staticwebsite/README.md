# 🪣 Static Website Hosting on AWS S3 using Terraform

## 📌 What is this project?

This project uses **Terraform** (an Infrastructure as Code tool) to automatically create an **AWS S3 bucket** and host a **static website** on it — all without clicking around in the AWS console manually.

---

## ⭐ STAR Explanation

### 🔴 Situation — What was the problem?
Hosting a static website (just HTML files — no backend, no server) on the internet usually requires manually setting up cloud storage, configuring permissions, and making files publicly accessible. Doing this by hand in the AWS console every time is slow, error-prone, and hard to repeat.

---

### 🎯 Task — What did I want to do?
I wanted to:
- Create an S3 bucket on AWS automatically using code
- Upload my `index.html` and `error.html` files to it
- Make the bucket publicly accessible so anyone can visit the website
- Configure it to behave like a real website (with a proper homepage and error page)

---

### ⚙️ Action — What did I do?
I wrote a **Terraform configuration file** that does all of the above in one go.  
Instead of clicking through AWS manually, I just run `terraform apply` and everything gets set up automatically.

---

### 🛠️ Method — How exactly did it work? (Step-by-step)

Here's what each part of the Terraform code does, in plain English:

#### 1. 🪣 Created the S3 Bucket
```hcl
resource "aws_s3_bucket" "mybucket" { ... }
```
This creates a new storage bucket on AWS (like a folder in the cloud) with a name provided via a variable.

---

#### 2. 👑 Set Bucket Ownership
```hcl
resource "aws_s3_bucket_ownership_controls" "example" { ... }
```
This tells AWS: *"The bucket owner should be in full control of all files uploaded here."*  
Setting `object_ownership = "BucketOwnerPreferred"` ensures the account that created the bucket owns everything in it.

---

#### 3. 🔓 Turned Off All Public Access Blocks
```hcl
resource "aws_s3_bucket_public_access_block" "example" { ... }
```
By default, AWS blocks all public access to S3 buckets for safety.  
This step **turns off those blocks** so we can make our website files visible to the public internet.

---

#### 4. 📢 Set the Bucket ACL to Public-Read
```hcl
resource "aws_s3_bucket_acl" "example" {
  acl = "public-read"
}
```
ACL = Access Control List. Setting it to `public-read` means: *"Anyone on the internet can read/view the files in this bucket."*  
This runs **after** the ownership and access block steps are done (that's what `depends_on` ensures).

---

#### 5. 📄 Uploaded the Website Files
```hcl
resource "aws_s3_object" "index" { ... }
resource "aws_s3_object" "error" { ... }
```
These two blocks upload `index.html` (the main homepage) and `error.html` (shown when a page is not found) directly into the S3 bucket. Both are set to `public-read` so visitors can access them.

---

#### 6. 📋 Added a Bucket Policy for Public Access
```hcl
resource "aws_s3_bucket_policy" "public_read" { ... }
```
This is an extra layer of permission on top of the ACL. It creates a **policy** that explicitly says:  
*"Allow anyone (`"Principal": "*"`) to perform the `GetObject` action"* — meaning anyone can view/download files from this bucket.

---

#### 7. 🌐 Enabled Static Website Hosting
```hcl
resource "aws_s3_bucket_website_configuration" "website" { ... }
```
This is the final step that turns the S3 bucket into an actual website:
- `index.html` → loads when someone visits the root URL (`/`)
- `error.html` → loads when a page doesn't exist (like a 404 page)

---

## 📁 Project Structure

```
.
├── main.tf          # All Terraform resources (the code explained above)
├── variables.tf     # Defines the bucket name variable
├── index.html       # Your website's homepage
└── error.html       # Your website's error page
```

---

## 🚀 How to Run This Project

### Prerequisites
- [Terraform](https://developer.hashicorp.com/terraform/downloads) installed
- [AWS CLI](https://aws.amazon.com/cli/) configured with your credentials (`aws configure`)

### Steps

```bash
# 1. Clone this repository
git clone https://github.com/your-username/your-repo-name.git
cd your-repo-name

# 2. Initialize Terraform (downloads AWS provider)
terraform init

# 3. Preview what will be created
terraform plan

# 4. Create everything on AWS
terraform apply
```

When prompted, type `yes` to confirm.

After it finishes, Terraform will output the **website URL** — open it in your browser and your site is live! 🎉

---

## 🧹 To Delete Everything

```bash
terraform destroy
```

This removes all the AWS resources created by this project so you don't get charged.

---

## 📚 Key Concepts Learned

| Concept | What it means |
|---|---|
| **Terraform** | Write code to create cloud infrastructure automatically |
| **S3 Bucket** | Cloud storage on AWS (like Google Drive, but for developers) |
| **ACL (Access Control List)** | Controls who can read/write files |
| **Bucket Policy** | JSON rules that define permissions for the bucket |
| **Static Website** | A website made of plain HTML/CSS/JS — no server needed |
| **IaC (Infrastructure as Code)** | Managing cloud infrastructure using code instead of manual clicks |

---

## ⚠️ Important Note

This setup makes your S3 bucket **fully public**. This is fine for a static website, but **never store sensitive files** (passwords, private data) in a public bucket.

---

## 🙋‍♂️ Author

Made with ❤️ using Terraform and AWS S3.  
Feel free to fork, star ⭐, and use this as a starting template!
