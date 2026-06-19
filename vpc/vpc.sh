#!/usr/bin/env bash
VPC_ID = $(aws ec2 create-vpc --cidr-block "172.1.0.0/16" --region us-east-1b --tag-specification 'ResourceType=vpc, Tags[{key=Name,Value=my-vpc-3}]' --query Vpc.VpcId --output text)
echo "VPC_ID: $VPC_ID"

#Turn on the dns hostnames
aws ec2 modify-vpc-attribute --vpc-id $VPC_ID --enable-dns-hostnames "{\value\":true}"

#Creating internet gateway
IGW_ID = $(aws ec2 create-internet-gateway) --query Internet

#attach the igw to vpc
aws ec2 attach-internet-gateway --internet-gateway-id $IGW_ID --vpc-id $VPC_ID

#Creating subnets
SUBNET_ID= $(aws ec2 create-subnet --vpc-id $VPC_ID --cidr-block "172.1.0.0/20" --query Subnet.SubnetID --output text)

echo "SUBNET_ID: $SUBNET_ID"

#auto assign ipv4
aws ec2 modify-subnet-attribute --subnet-id $SUBNET_ID --map-public-ip-on-launch

#Creating a Route table
RT_ID=$(aws ec2 describe-route-table --filters "Name=vpc-id,Values= $VPC_ID" "Name=association.main,Values=true" --query "RouteTables[].RouteTableId[]" --output text)
echo "RT_ID: $RT_ID"

#explicity associate subnet
ASSOC_ID=$aws ec2 associate-route-table --route-table-id $RT_ID --subnet-id $SUBNET_ID --query AssociationId --output text
echo "ASSOC_ID: $ASSOC_ID"
# Adding route to the route table
aws ec2 create-route --route-table-id $RT_ID --destination-cidr-block 0.0.0.0/0 --gateway-id $IGW



