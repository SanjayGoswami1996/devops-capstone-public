pipeline {
    agent any
    environment {
        ECR_URL = "669031107875.dkr.ecr.us-east-1.amazonaws.com"
        REPO_NAME = "devops-capstone-node-app"
        APP_NAME = "node-app"
    }
    stages {
        stage('Stage 1: Checkout') { 
            steps {
                checkout scm 
            }
        }
        stage('Stage 2: Build & Publish') { 
            steps {
                script {
                    sh "docker build -t ${ECR_URL}/${REPO_NAME}:latest ."
                    sh "docker push ${ECR_URL}/${REPO_NAME}:latest"
                }
            }
        }
        stage('Stage 3: Deploy to App Host') { 
            steps {
                sshagent(['app-server-key']) {
                    sh "ssh -o StrictHostKeyChecking=no ubuntu@10.0.20.254 'docker stop ${APP_NAME} || true && docker rm ${APP_NAME} || true && docker pull ${ECR_URL}/${REPO_NAME}:latest && docker run -d --name ${APP_NAME} -p 80:3000 ${ECR_URL}/${REPO_NAME}:latest'"
                }
            }
        }
    }
}