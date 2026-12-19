# Innovatech Solutions – Case Study 3

This document provides an overview of the infrastructure I designed and implemented for Case Study 3 of the Innovatech Solutions project.

![Business Context](Images/businesscontext.png)

The main goal of this case study was to expand the existing infrastructure by implementing a centralized monitoring and observability solution.

The focus was on monitoring infrastructure, collecting metrics, visualizing system performance and improving the visibility of the overall environment using monitoring and DevOps tools.

## Architecture

![Network Diagram](./Docs/images/networkdiagram.png)

The infrastructure builds upon the previously developed AWS environment and introduces additional components for centralized monitoring.

The goal was to create a monitoring environment capable of providing insights into the availability, performance and operational status of the infrastructure.

### AWS Environment

The AWS environment contains the infrastructure developed during the previous case studies, with additional components for monitoring.

The main components include:

- EC2 instances
- VPC
- Private networking
- Security Groups
- Monitoring infrastructure

The AWS environment hosts the services required for monitoring and collecting infrastructure metrics.

### Monitoring Environment

The monitoring environment contains the components responsible for collecting, storing and visualizing monitoring data.

These components provide insight into the operational status and performance of the infrastructure.

## Infrastructure as Code

I used **Terraform** to manage the AWS infrastructure.

Terraform manages components such as:

- EC2 instances
- VPC
- Subnets
- Route tables
- Security Groups
- Monitoring infrastructure

Using Terraform allows the infrastructure to be deployed and maintained consistently through Infrastructure as Code.

## Monitoring and Observability

The main component of this case study was implementing a centralized monitoring solution.

The monitoring environment provides visibility into the infrastructure and allows system performance and availability to be monitored from a central location.

The solution focuses on collecting infrastructure metrics and making them available for analysis and visualization.

## Metrics Collection

I configured monitoring to collect information about the infrastructure and its operational status.

The collected metrics provide information about:

- CPU usage
- Memory usage
- Disk usage
- System availability
- Network activity
- Service performance

This allows potential performance issues and infrastructure problems to be identified more easily.

## Dashboards and Visualization

I implemented dashboards to visualize the collected monitoring data.

The dashboards provide an overview of the infrastructure and make it easier to identify abnormal behaviour and performance issues.

![Monitoring Dashboard](Images/monitoringdashboard.png)

The dashboards allow infrastructure metrics to be monitored from a central location instead of having to inspect individual systems separately.

## Automation and DevOps

An important aspect of this case study was improving the deployment and management of the infrastructure through automation.

I used Infrastructure as Code and automation practices to make deployments more consistent and repeatable.

The implementation builds upon the DevOps practices introduced in the previous case studies.

## Network Security

The infrastructure uses private networking to limit direct exposure of internal services.

The main security measures include:

- Private infrastructure components
- AWS Security Groups controlling network traffic
- Restricted access to monitoring services
- Centralized monitoring
- Controlled communication between infrastructure components

The monitoring environment is intended to be accessible only through the required network paths.

## Testing

I tested the main components of the infrastructure, including:

- Monitoring service availability
- Metrics collection
- Communication between monitoring components
- Infrastructure monitoring
- Dashboard functionality
- System performance visualization
- Infrastructure deployment
- Network connectivity

The testing was used to verify that the monitoring environment could collect and visualize the required infrastructure metrics.

## Problems Encountered

During implementation, I encountered several challenges related to configuring the monitoring environment and integrating the different infrastructure components.

One of the main challenges was ensuring that monitoring data could be collected correctly from the infrastructure.

Another challenge was configuring the monitoring dashboards to display relevant information in a clear and useful way.

I also had to consider how the monitoring infrastructure could be integrated with the existing AWS environment without unnecessarily exposing internal services.

## Final Result

The final Case Study 3 implementation consists of an expanded AWS environment with centralized monitoring and infrastructure observability.

The main components include:

- AWS EC2
- AWS VPC
- Terraform
- Monitoring infrastructure
- Metrics collection
- Monitoring dashboards

The implemented solution provides centralized visibility into the infrastructure and allows system performance and availability to be monitored.

The case study further developed the infrastructure created during the previous case studies by introducing monitoring and observability capabilities.
