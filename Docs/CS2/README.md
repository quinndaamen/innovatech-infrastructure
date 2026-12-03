# Innovatech Solutions – Case Study 2

This document provides an overview of the infrastructure I designed and implemented for Case Study 2 of the Innovatech Solutions project.

![Business Context](Images/businesscontext.png)

The main goal of this case study was to expand the existing AWS infrastructure by introducing a simulated on-premise network and implementing a Security Orchestration, Automation and Response (SOAR) solution.

The focus was on centralized security logging, threat detection, alerting and automated responses using the Elastic Stack.

## Architecture

![Network Diagram](Images/networkdiagram.png)

The infrastructure consists of the previously created AWS environment and a simulated on-premise network hosted in Educloud.

The goal was to connect both environments and create a hybrid infrastructure.

The on-premise environment contains the internal network components and servers used for testing security monitoring and detection.

### AWS Environment

The AWS environment contains the infrastructure from Case Study 1, with additional components for the Elastic Stack.

The main components include:

- EC2 instance running the Elastic Stack
- Private networking
- Security Groups
- WireGuard instance for VPN connectivity

The Elastic Stack is hosted on a private EC2 instance and is used as the central location for collecting and analysing security-related logs.

### On-Premise Environment

The on-premise environment is hosted in Educloud.

It contains:

- OPNsense firewall
- Bind9 DNS server
- Ubuntu server
- Windows server
- WireGuard

The Ubuntu and Windows servers are used as sources for security-related logs.

I configured private DNS resolution using Bind9 to allow internal systems to resolve services within the network.

I also attempted to establish a WireGuard VPN connection between AWS and the on-premise network. However, I was unable to get the connection fully operational during this case study.

## Infrastructure as Code

I used **Terraform** to manage the AWS infrastructure.

Terraform manages components such as:

- EC2 instances
- VPC
- Subnets
- Route tables
- Security Groups
- WireGuard instance

The on-premise environment was configured separately using the available Educloud environment and its networking tools.

## Elastic Stack

The main component of this case study was the implementation of a private Elastic Stack deployment.

I used:

- Elasticsearch
- Kibana
- Logstash

Elasticsearch is used to store and index collected logs, while Kibana provides the interface for searching, analysing and visualizing the collected data.

Logstash is used to process and transform incoming log data before forwarding it to Elasticsearch.

The Elastic Stack is hosted on a private EC2 instance.

## Log Collection

I configured centralized log collection from the Ubuntu and Windows servers running inside the simulated on-premise network.

The collected logs include authentication-related events, which are used to identify suspicious activity.

The main focus was on monitoring failed login attempts.

This allowed me to collect security events from different operating systems and analyse them from one central location.

## SOAR and Threat Detection

The main security use case I implemented was detecting repeated failed login attempts.

I configured an alert to identify failed authentication attempts on the Ubuntu and Windows servers.

The detection allows suspicious login activity to be identified centrally instead of having to inspect the logs on each individual server.

The goal of the SOAR implementation was to centralize security monitoring and provide a foundation for automated responses to detected threats.

## Monitoring and Dashboards

I used Kibana to visualize the collected security events and monitor the Elastic Stack.

The dashboards provide an overview of information such as:

- Authentication events
- Failed login attempts
- Security-related events
- System metrics

![Security Dashboard](Images/securitydashboard.png)

These dashboards make it easier to identify suspicious activity and monitor the collected logs.

## Network Security

The infrastructure uses private networking to limit direct exposure of internal services.

The main security measures include:

- Private Elastic Stack deployment
- OPNsense as the on-premise firewall
- Bind9 for private DNS resolution
- Security Groups controlling AWS network traffic
- WireGuard for the planned VPN connectivity
- Centralized collection of security logs

The Elastic Stack is not intended to be publicly accessible. Access is restricted to the required systems and network paths.

## Testing

I tested the main components of the infrastructure, including:

- Elastic Stack availability
- Elasticsearch connectivity
- Kibana accessibility
- Log ingestion from Ubuntu
- Log ingestion from Windows
- Log processing
- Authentication event collection
- Failed login detection
- Kibana dashboards
- Private DNS resolution
- Network connectivity

The log collection and security detection functionality was successfully implemented.

The main partial result was the WireGuard VPN connection between AWS and the on-premise network, which I was unable to get fully operational.

## Problems Encountered

During implementation, I encountered several problems, particularly with networking and connecting the different environments.

One of the main challenges was establishing the WireGuard VPN connection between AWS and Educloud. I was unable to get the connection fully operational, which meant that the planned direct connectivity between both environments was not completed.

Another challenge was configuring the Elastic Stack to receive and correctly process logs from different operating systems. Windows and Ubuntu generate logs in different formats, so the collection and processing configurations needed to account for these differences.

I also had to configure the networking and DNS resolution within the simulated on-premise environment to allow internal systems to communicate using private hostnames.

## Final Result

The final Case Study 2 implementation consists of an AWS environment and a simulated on-premise network, with a centralized Elastic Stack deployment for security monitoring.

The main components include:

- AWS EC2
- AWS VPC
- Terraform
- Educloud
- OPNsense
- Bind9
- Ubuntu Server
- Windows Server
- WireGuard
- Elasticsearch
- Kibana
- Logstash

The implemented solution allows security-related logs from Windows and Ubuntu servers to be collected and analysed centrally.

I also implemented detection for failed login attempts and dashboards for visualizing security events.

Although the planned VPN connectivity was not fully completed, the case study provided experience with hybrid networking, centralized logging and security monitoring.