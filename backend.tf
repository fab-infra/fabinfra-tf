terraform {
  backend "s3" {
    bucket                      = "fabinfra-net-terraform"
    key                         = "terraform.tfstate"
    region                      = "rbx"
    # access_key                  = "" # to set in AWS_ACCESS_KEY_ID env var
    # secret_key                  = "" # to set in AWS_SECRET_ACCESS_KEY env var
    skip_credentials_validation = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    use_lockfile                = true
    endpoints = {
      s3 = "https://s3.rbx.io.cloud.ovh.net"
    }
  }
}
