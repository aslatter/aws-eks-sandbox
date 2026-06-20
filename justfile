
default: k8s
clean: clean-init

init:
    terraform -chdir=init init
    terraform -chdir=init apply -auto-approve -var-file=../terraform.tfvars -compact-warnings

eks: init
    terraform -chdir=eks init
    terraform -chdir=eks apply -auto-approve -var-file=../terraform.tfvars -compact-warnings

k8s: eks
    terraform -chdir=k8s init
    terraform -chdir=k8s apply -auto-approve -var-file=../terraform.tfvars -compact-warnings

clean-init: clean-eks
    terraform -chdir=init destroy -auto-approve -var-file=../terraform.tfvars -compact-warnings

clean-eks: clean-k8s
    terraform -chdir=eks state rm "aws_resourcegroups_group.group" || true
    terraform -chdir=eks destroy -auto-approve -var-file=../terraform.tfvars -compact-warnings

clean-k8s:
    ./scripts/clean_node_pools.sh
    ./scripts/clean_ec2.sh

kubeconfig:
    #!/usr/bin/bash
    set -euo pipefail
    terraform -chdir=eks output -json eks | jq -r .kubeconfig > ~/.kube/config
