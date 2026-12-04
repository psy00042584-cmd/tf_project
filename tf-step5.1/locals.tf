locals {
    project = "${var.my_id}-IaC-3tier-V1"
    common_tags = {
        Project = local.project
        Environment = var.environment
        ManageBy = "Terraform"
    }
    azs = {
        a= "${var.region}a"
        c= "${var.region}c"
    }
    public_subnets = {
        a = "10.0.1.0/24"
        c = "10.0.2.0/24"
    }
    app_subnets = {
        a = "10.0.11.0/24"
        c = "10.0.12.0/24"
    }
    db_subnets = {
        a = "10.0.21.0/24"
        c = "10.0.22.0/24"
    }
}
