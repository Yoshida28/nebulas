# Jenkins + EC2

1. Run on EC2:

```bash
cd ~/nebulas
chmod +x scripts/ci/ec2/bootstrap-ubuntu.sh scripts/ci/ec2/deploy.sh
./scripts/ci/ec2/bootstrap-ubuntu.sh
sudo cp scripts/ci/ec2/templates/.env.production.example /var/www/nebulas/shared/.env.production
sudo chown ubuntu:ubuntu /var/www/nebulas/shared/.env.production
chmod 600 /var/www/nebulas/shared/.env.production
```

2. In Jenkins:
- Add SSH credential id `ec2-ssh-key`
- Use repository Jenkinsfile
- Configure GitHub webhook: `/github-webhook/`
