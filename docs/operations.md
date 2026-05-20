# Operations guide

## Validate AWS access

```bash
aws sts get-caller-identity
aws configure get region
```

## Validate EKS access after deployment

```bash
aws eks update-kubeconfig --region <region> --name <cluster-name>
kubectl get nodes
```

## Validate Helm release

```bash
helm list -n terraform-enterprise
kubectl get pods -n terraform-enterprise
```

## Validate health endpoint

```bash
curl https://<tfe-hostname>/_health_check
```

## Troubleshooting

Check application pods:

```bash
kubectl describe pod -n terraform-enterprise
kubectl logs -n terraform-enterprise deploy/terraform-enterprise
```

Check database/redis reachability from a temporary pod:

```bash
kubectl run netcheck -n terraform-enterprise --rm -it --image=busybox -- sh
```

## Security notes

Do not commit:

- TFE license
- AWS credentials
- database passwords
- Redis auth token
- encryption password
- TLS private keys

Use Terraform Enterprise/HCP Terraform sensitive variables, Vault, or external secret operators for production.

