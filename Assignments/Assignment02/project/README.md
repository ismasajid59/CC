# Assignment 02 - Multi-Tier Web Stack

## Project Overview

This project implements a multi-tier web infrastructure
using Terraform, AWS EC2, Nginx and Apache.

The system provides HTTPS, load balancing, caching,
backend failover, custom error pages, rate limiting
and automated backend health monitoring.

## Technologies Used

- Amazon Web Services (AWS)
- Terraform
- Amazon EC2
- Amazon Linux 2023
- Nginx
- Apache HTTP Server
- Bash Scripting
- GitHub Codespaces

## Architecture

```mermaid
flowchart TD
    A[Client Browser] -->|HTTPS 443| B[Internet Gateway]
    subgraph VPC[AWS VPC - Public Subnet]
        B --> C[Nginx Reverse Proxy]
        C -->|Private HTTP| D[Web-1 Primary]
        C -->|Private HTTP| E[Web-2 Primary]
        C -.->|Failover| F[Web-3 Backup]
        G[Health Monitor] --> D
        G --> E
        G --> F
    end
```

## AWS Infrastructure

- Region: ap-southeast-1 (Singapore)
- Availability Zone: ap-southeast-1a
- VPC CIDR: 10.0.0.0/16
- Public Subnet: 10.0.10.0/24
- Four EC2 instances
- Internet Gateway
- Default Route Table
- Nginx and Backend Security Groups

The VPC is created in the root main.tf file.
Its VPC ID and default route table ID are passed
to the networking module.

The public subnet uses the VPC main route table.
The default route directs internet traffic through
the Internet Gateway.

## Terraform Modules

### Networking Module

Configures the public subnet, Internet Gateway
and default route table.

Inputs include the VPC ID, route table ID,
subnet CIDR and Availability Zone.

Outputs include the subnet ID, Internet Gateway ID
and route table ID.

### Security Module

Creates security groups for the Nginx proxy
and Apache backend servers.

### Webserver Module

Creates reusable EC2 instances with individual
server names, roles, security groups and User Data.

Outputs include instance IDs, private IP addresses
and public IP addresses.

## Security Group Rules

| Server | Port | Source |
|--------|------|--------|
| Nginx | 22 | Authorized Codespace IP |
| Nginx | 80 | Internet |
| Nginx | 443 | Internet |
| Backend | 22 | Authorized Codespace IP |
| Backend | 80 | Nginx Security Group |

## Prerequisites

- AWS lab account
- Configured AWS CLI credentials
- Terraform installed
- GitHub Codespace
- SSH key pair
- Configured terraform.tfvars file

## Deployment Instructions

1. Configure AWS CLI credentials.
2. Prepare the Terraform variables.
3. Generate an SSH key pair.
4. Run terraform init.
5. Run terraform validate.
6. Run terraform plan.
7. Review and apply the Terraform plan.
8. Retrieve server addresses using terraform output.
9. Configure Nginx with the backend private IPs.
10. Validate and restart Nginx.

## Nginx Configuration

Nginx acts as a reverse proxy and terminates HTTPS
using a self-signed SSL certificate.

Web-1 and Web-2 are primary backend servers.
Web-3 is configured as a backup server.

Round-robin load balancing distributes requests
between the primary servers.

The backend-check endpoint bypasses the cache
for accurate load balancing and failover testing.

## Caching

Nginx stores eligible backend responses locally.

- MISS: Response retrieved from the backend.
- HIT: Response retrieved from the Nginx cache.

## Advanced Configuration

- Custom HTTP 404, 502 and 503 error pages.
- Rate limiting of two requests per second.
- HTTP 429 for excessive requests.
- Backend health checks every 30 seconds.
- Failure alerts and health status logging.

## Testing

The following tests are included in the assignment:

| Test | Expected Result |
|------|-----------------|
| HTTPS | HTTP 200 |
| HTTP redirect | HTTP 301 |
| Load balancing | Web-1 and Web-2 |
| Cache test | MISS followed by HIT |
| Primary failure | Remaining primary responds |
| Both primaries unavailable | Web-3 responds |
| Missing webpage | Custom HTTP 404 |
| All backends unavailable | Custom HTTP 502 |
| Service unavailable | Custom HTTP 503 |
| Rate limiting | HTTP 429 |
| Health monitoring | Healthy status and failure alerts |

Actual test results are documented in the
assignment screenshots and solution report.

## Log Locations

- /var/log/nginx/access.log
- /var/log/nginx/error.log
- /var/log/backend-health.log
- /var/log/cloud-init-output.log

## Troubleshooting

- For Nginx configuration errors, run sudo nginx -t.
- For backend failures, check Apache service status.
- For HTTPS warnings, verify the self-signed certificate.
- For connection errors, check security group rules.
- For cache issues, inspect the Nginx access log.
- For installation errors, inspect the cloud-init log.

## System Limitations

The backup test demonstrates backend failover.

However, the infrastructure uses one Nginx proxy
and one Availability Zone. Therefore, the proxy
and Availability Zone remain single points of failure.

## Cleanup

After completing all tests, review and execute
terraform destroy.

Verify that no managed resources remain in the
Terraform state and that the assignment resources
have been removed from the AWS console.

## Conclusion

This project demonstrates infrastructure as code,
multi-tier web deployment, reverse proxy configuration,
load balancing, caching, backend failover, security
and automated health monitoring using AWS and Terraform.
