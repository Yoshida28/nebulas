pipeline {
  agent any

  options {
    timestamps()
    disableConcurrentBuilds()
  }

  parameters {
    string(name: 'BRANCH', defaultValue: 'main', description: 'Git branch to deploy')
  }

  environment {
    REPO_URL = 'https://github.com/Yoshida28/nebulas.git'
    EC2_HOST = '18.233.167.229'
    EC2_USER = 'ubuntu'
    DEPLOY_PATH = '/var/www/nebulas'
    HEALTHCHECK_URL = 'http://127.0.0.1:3000/health'
  }

  stages {
    stage('Checkout') {
      steps {
        checkout scm
      }
    }

    stage('Deploy to EC2') {
      steps {
        sshagent(credentials: ['ec2-ssh-key']) {
          sh '''
            ssh -o StrictHostKeyChecking=no "${EC2_USER}@${EC2_HOST}" \
              "export REPO_URL='${REPO_URL}' BRANCH='${BRANCH}' DEPLOY_PATH='${DEPLOY_PATH}' HEALTHCHECK_URL='${HEALTHCHECK_URL}' && bash -s" < scripts/ci/ec2/deploy.sh
          '''
        }
      }
    }
  }
}
