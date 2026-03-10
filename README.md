## My Approach & Architectural Decisions

When I started this assignment, my main goal was to build something that isn't just functional, but also **production-ready, strictly governed, and easy to maintain**. Here is a breakdown of the key decisions I made:

### 1. Public First, Modular Architecture

I decided to break down the infrastructure into three distinct modules: `networking`, `compute`, and `storage`.

- **Why Modular?** In the real world, infrastructures evolve. By decoupling these components, we can easily swap out pieces later.
- **Public Subnet & No NAT:** To keep the infrastructure streamlined and reduce unnecessary costs, I opted to place the EC2 instance directly into a public subnet, entirely removing the need for a complex NAT Gateway setup. This achieves the deployment requirements without over-engineering the networking layer.

### 2. Strict Variable Management (No Defaults!)

If you look at the Terraform files, you'll notice I completely avoided using generic, flat variables (like `var.vpc_cidr` or `var.instance_type`). Instead, everything is grouped into **Complex Object Variables** (like `network_config` and `compute_config`). Furthermore, I deliberately removed all `default` values from the modules.

- **Why?** I believe infrastructure should be explicit. By removing defaults, I'm forcing the user (or the CI/CD pipeline) to explicitly define exactly what they want to build via the `terraform.tfvars` file. Grouping them into objects also makes the configuration payloads much cleaner and easier to read.
- **How do we handle optional stuff then?** Great question! For variables that _are_ truly optional (like `user_data`), I used Terraform's `try()` and `coalesce()` functions in the resource blocks. This ensures the code evaluates safely and doesn't crash if a value is intentionally left out of the `tfvars` object!

### 3. Dynamic Provisioning over Hardcoding

- **Dynamic AMIs:** Hardcoding AMI IDs is a recipe for maintenance headaches since they change by region and get updated frequently. Instead, my compute module dynamically fetches the latest Amazon Linux 2 image at runtime based on the region.
- **Dynamic SSH Keys:** No need to bring your own SSH key! The infrastructure automatically generates a secure RSA-4096 private key, registers it with AWS, and exports a `.pem` file directly into your local Terraform folder.
- **Deploying the App:** To meet the end-to-end requirement of running the Python Flask app, I used Terraform `remote-exec` provisioners. These provisioners automatically log into the newly spun-up EC2 instance using the dynamically generated SSH key, install Docker, build the Docker image natively from the provided application source code, and run the container—all in one smooth motion.

### 4. Consistent Naming Conventions

Every single resource in the AWS environment is tagged and named using the `smallcase_<service_name>` prefix (e.g., `aws_vpc.smallcase_vpc`).

- **Why?** If this were deployed in a shared AWS account, we need to know exactly what belongs to this project. A strict naming convention prevents overlap and makes cost-tracking a breeze.

### 5. Native Infrastructure Testing

Infrastructure is code, and code needs to be tested. Instead of relying on third-party frameworks like Terratest (which requires writing Go code), I opted for Terraform's native testing framework (`terraform test`).

- **Why?** It allowed me to write property tests directly in HCL (`*.tftest.hcl`). This significantly lowers the barrier to entry for the team and allows us to validate the infrastructure logic safely against mocked plan phases without actually spinning up resources or messing with state files.

---

## The Application Itself

The application provided is a simple, stateless Python Flask API.

- It's containerized using a clean, multistage Docker setup.
- It exposes a `/api/v1` endpoint.
- Every time you hit it with a `GET` request, it returns a JSON response containing a random string.

---

## How to Test Drive This Setup

Ready to spin it up? Here is exactly what you need to do:

- [Terraform `~> 1.0`](https://developer.hashicorp.com/terraform/downloads) installed on your machine.
- AWS CLI securely configured with your IAM credentials.

### Step-by-Step Deployment

1.  **Jump into the terraform directory:**

    ```bash
    cd terraform
    ```

2.  **Initialize the project:**

    ```bash
    terraform init
    ```

3.  **Validate the Code:**

    ```bash
    terraform validate
    ```

    _(I always run this to ensure no syntax errors slipped in!)_

4.  **Run the Infrastructure Tests:**

    ```bash
    terraform test
    ```

    _(Watch all the native HCL property tests pass with flying colors!)_

5.  **Plan and Deploy:**
    ```bash
    terraform plan
    terraform apply --auto-approve
    ```

### Verify It Works!

Once the deployment finishes, Terraform will spit out an `api_endpoint` in the terminal outputs.
Grab that IP address and run a quick curl command to see the Flask app doing its magic:

```bash
curl http://<INSTANCE_PUBLIC_IP>:8081/api/v1
```

### SSH Access

Want to inspect the container natively on the host? The deployment process automatically generates a secure SSH `.pem` key right in your `terraform` directory for you (e.g., `dev-ec2-app-key.pem`).

Just SSH in like this, making sure the local `.pem` has correct permissions:

```bash
chmod 400 dev-ec2-app-key.pem
ssh -i dev-ec2-app-key.pem ec2-user@<INSTANCE_PUBLIC_IP>
```

### Cleaning Up

When you're done reviewing, don't forget to tear it all down so you don't keep getting billed for the EC2 instance!

```bash
terraform destroy --auto-approve
```

---

Thanks again for the opportunity to work on this challenge. I'm really looking forward to discussing it with the team!
