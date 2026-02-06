pipeline {
    agent any

    parameters {
        string(name: 'IMAGE_TAG', defaultValue: 'latest', description: 'Tag for the Docker image')
        // Added the App Host Private IP as a parameter for flexibility
        string(name: 'APP_HOST_IP', defaultValue: '10.0.20.254', description: 'Private IP of the App Server')
    }

    environment {
        AWS_ACCOUNT_ID = "669031107875" [cite: 10]
        AWS_REGION     = "us-east-1" [cite: 10]
        REPO_NAME      = "devops-capstone-node-app" [cite: 10]
        ECR_URL        = "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com" [cite: 10, 11]
        AWS_CREDS_ID   = 'aws-ecr-creds' [cite: 10]
        // This must match the ID of the SSH private key stored in Jenkins Credentials
        SSH_CREDS_ID   = 'app-host-ssh-key' 
    }

    stages {
        stage('Stage 1: Checkout') { 
            steps {
                checkout scm [cite: 10, 12]
            }
        }

        stage('Stage 2: Build & Publish') { 
            steps {
                script {
                    // Authenticates and pushes to ECR [cite: 13]
                    docker.withRegistry("https://${ECR_URL}", "ecr:${AWS_REGION}:${AWS_CREDS_ID}") { [cite: 10, 13]
                        echo "Building image: ${ECR_URL}/${REPO_NAME}:${params.IMAGE_TAG}" [cite: 10, 14]
                        def nodeAppImage = docker.build("${ECR_URL}/${REPO_NAME}:${params.IMAGE_TAG}") [cite: 10, 13]
                        
                        echo "Pushing image to ECR..." [cite: 10]
                        nodeAppImage.push() [cite: 10, 15]
                    }
                }
            }
        }

        // --- NEW DEPLOYMENT STAGE FOR SUBTASK 3 ---
        stage('Stage 3: Deploy to App Host') {
            steps {
                script {
                    // Uses the sshagent plugin to handle the SSH key securely
                    sshagent([env.SSH_CREDS_ID]) {
                        sh """
                        ssh -o StrictHostKeyChecking=no root@${params.APP_HOST_IP} << 'EOF'
                            # 1. Login to ECR on the App Host
                            aws ecr get-login-password --region ${AWS_REGION} | docker login --username AWS --password-stdin ${ECR_URL}
                            
                            # 2. Check for and stop/remove the old container if it exists
                            if [ \$(docker ps -aq -f name=node-app) ]; then
                                echo "Stopping and removing existing container..."
                                docker stop node-app
                                docker rm node-app
                            fi
                            
                            # 3. Pull the updated image from ECR
                            docker pull ${ECR_URL}/${REPO_NAME}:${params.IMAGE_TAG}
                            
                            # 4. Run the new container on port 8081 (matching Target Group config)
                            docker run -d --name node-app -p 8081:8081 ${ECR_URL}/${REPO_NAME}:${params.IMAGE_TAG}
                        EOF
                        """
                    }
                }
            }
        }
    }
}