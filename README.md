# Innovatech Infrastructure

An individual project where I build an infrastructure for a fictional company named Innovatech Solutions. The main focus is IaC and automation. I started the project as an on-cloud network but later throughout the project made it Hybrid.

The project is being developed across multiple case studies, with each case study building further on the infrastructure and knowledge from the previous one.

## Overview

I build this project as part of my Cloud & Automation semester at Fontys ICT.

In my last project I created another Hybrid environment [Knowledge Hub Hybrid Infrastructure](https://github.com/quinndaamen/knowledge-hub-hybrid-infrastructure), but that one was much more minimal because it was my first time touching anything related to cloud and networks. Because of the experience I had since gained, I could learn new things faster and implement things I already knew.

The main focus of this project for me personally was to gain more knowledge about different tools. This is also why I chose AWS this time instead of Azure, which I had previously used already. The goal was to use tools that would be useful in my future career.

The assignment of the first case study/phase was to create an environment that was automated using IaC, well monitored, scalable and secure. At the same time, I had to think about which technologies to choose, be able to explain why I chose them and take costs into account.

## Why I Made This

First of all, this was the assignment given by the education program/teachers, but there was more freedom than last time. This time we were free to use whatever technologies we wanted, from on-premise to AWS/Google/Azure and whichever web application or monitoring solution we wanted to use, as long as we could explain why we chose that route.

I saw this project as a way to gain knowledge about technologies that could be used in companies I would be working for later.

I am also planning to study Cyber Security in the next semester, so gaining more knowledge about networks could give me a head start.

The project was created across different Case Studies:

## Case Studies

### Case Study 1

**Status: Finished**

[Case Study 1](https://github.com/quinndaamen/innovatech-infrastructure/tree/main/Docs/CS1) focused on building a resilient and scalable AWS infrastructure using Infrastructure as Code and DevOps practices.

I started the implementation by making a network using Terraform and building on top of that using a structured file system for all the components in the network. A big part of this phase was to implement an autoscalable web server, which I completed by using ECS Fargate as the compute and CloudWatch as the autoscaling metric.

More things I implemented were:

- A private network with only the Load Balancer and the GitHub runner on public subnets.
- Rolling updates of the web server code using a GitHub runner, GitHub Actions and ECR.
- A monitoring solution on a separate isolated EC2 instance running Prometheus and Grafana.
- A private Aurora PostgreSQL database accesible only to the webapp using Secrets manager.
- VPC separation between Compute, Database and Monitoring.
- Transit Gateway connectivity between the VPCs.
- VPC endpoints to allow private services to communicate with AWS services without direct internet access.

### Case Study 1 - AWS Infrastructure

![AWS Architecture](Docs/images/cs1-architecture.png)

## Technologies Used

### Infrastructure

- Terraform
- AWS CLI
- AWS:
  - EC2
  - ECS
  - ECR
  - S3
  - VPC
  - Aurora PostgreSQL
  - Secrets Manager
  - Transit Gateway
  - Application Load Balancer
  - Systems Manager
  - IAM
  - VPC Endpoints

### Monitoring

- Prometheus
- Grafana
- Amazon CloudWatch

### CI/CD

- GitHub
- GitHub Actions
- Self-hosted GitHub Runner
- Docker


### Case Study 2

**Status: Finished**

[Case Study 2](https://github.com/quinndaamen/innovatech-infrastructure/tree/main/Docs/CS2) is focussed on building on the previously created infrastructure but now adding an on-premise network and adding an SOAR system

The core of the project i have implemented is an Elastic stack SOAR solution that could detect and respond to set threaths. In my case i was able to create an alert for failed log-in attempts on an ubuntu and windows server running inside of the simulated on-premise network.

More things I implemented were:

- Private DNS Resolve using Bind9
- A private Elastic stack
- A Wireguard VPN connection between AWS and the on-premise network (could not implement due to problems)
- Dashboard for visualizing security events and System metrics

### Case Study 2 - Hybrid Infrastructure

![Hybrid Architecture](Docs/images/cs2-architecture.png)

## Technologies Used

### Infrastructure

- Terraform
- AWS CLI
- AWS:
  - EC2
  - ECS
  - ECR
  - S3
  - VPC
  - Wireguard instance
- Educloud (private cloud/on-premise)
  - Bind9
  - OPNsense
  - Wireguard

### Monitoring

- Elastic Stack:
  - Elasticsearch
  - Kibana
  - Logstash



### Case Study 3

**Status: Finished**

For case study 3 i decided to start from scratch again and also use GCP (google cloud platform). This is because i would not need to reuse any of the previously made infrastructure, and i would use google because i have no experience with it and i tought it would be a nice challenge.

For this project the main thing i made was an HR application for on and offboarding users. an Admin would login using Keycloak to portal.innovatech.qvnn.me (i got an own domain for this project). and then based on their role get either redirected to the on/offboarding page or to the employee's vdi desktop page. 

An user with the role admin or hr-admin are able to on and offboard users by filling in their name, email, departement and role (hr-staff, developter). These two differ in the applications that are installed to their vdi image

More things I implemented were:

- Custom VDI image per role (HR-staff: libreoffice, developer: nano)
- Archiving desktop data upon offboarding
- Using my own domain for acessing the application
- Keycloak authentication and oauth2-proxy
- Automated on and offboarding

### Case Study 3 - GCP HR Infrastructure

![GCP Architecture](Docs/images/cs3-architecture.png)

## Technologies Used

### Infrastructure
- Terraform
- GCP:
  - GKE
    - Namespace
    - Node pools
  - Artifact Repository
  - Secrets manager
  - Cloud NAT (biggest improvement)
  - Cloud SQL

- Webtop VDI image

### Monitoring
- Google Cloud Monitoring

### Automation
- Python:
  - Portal
  - Worker

- Helm 

### Identity & Access Management
- Keycloak

