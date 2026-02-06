pipeline {
    agent any

    parameters {
        string(name: 'IMAGE_TAG', defaultValue: 'latest', description: 'Tag for the Docker image')
        string(name: 'APP_HOST_IP', defaultValue: '10.0.20.254', description: 'Private IP of the App Server')
    }

    environment {
        AWS_ACCOUNT_ID = "669031107875"
        AWS_REGION     = "us-east-1"
        REPO_NAME      = "devops-capstone-node-app"
        ECR_URL        = "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
        AWS_CREDS_ID   = 'aws-ecr-creds'
        SSH_CREDS_ID   = 'ubuntu' 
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
                    docker.withRegistry("https://${env.ECR_URL}", "ecr:${env.AWS_REGION}:${env.AWS_CREDS_ID}") {
                        echo "Building image: ${env.ECR_URL}/${env.REPO_NAME}:${params.IMAGE_TAG}"
                        def nodeAppImage = docker.build("${env.ECR_URL}/${env.REPO_NAME}:${params.IMAGE_TAG}")
                        
                        echo "Pushing image to ECR..."
                        nodeAppImage.push()
                    }
                }
            }
        }

        stage('Stage 3: Deploy to App Host') {
            steps {
                script {
                    sshagent([env.SSH_CREDS_ID]) {
                        // The -T flag disables pseudo-terminal allocation to avoid TTY errors
                        // Using 'REMOTESCRIPT' ensures the remote shell parses the block correctly
                        sh """
                        ssh -o StrictHostKeyChecking=no -T ubuntu@${params.APP_HOST_IP} << 'REMOTESCRIPT'
                            # 1. Ensure AWS CLI is installed (Fixes 'aws command not found')
                            if ! command -v aws &> /dev/null; then
                                echo "Installing AWS CLI..."
                                sudo apt-get update && sudo apt-get install unzip -y
                                curl 'https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip' -o 'awscliv2.zip'
                                unzip -o awscliv2.zip
                                sudo ./aws/install --update
                            fi

                            # 2. Login to ECR
                            aws ecr get-login-password --region ${env.AWS_REGION} | sudo docker login --username AWS --password-stdin ${env.ECR_URL}
                            
                            # 3. Stop and remove existing container if it exists
                            if [ \$(sudo docker ps -aq -f name=node-app) ]; then
                                echo "Stopping and removing existing container..."
                                sudo docker stop node-app
                                sudo docker rm node-app
                            fi

                            # 4. Pull and Run
                            echo "Pulling latest image from ECR..."
                            sudo docker pull ${env.ECR_URL}/${env.REPO_NAME}:${params.IMAGE_TAG}
                            
                            echo "Starting new container on port 8081..."
                            sudo docker run -d --name node-app -p 8081:8081 ${env.ECR_URL}/${env.REPO_NAME}:${params.IMAGE_TAG}
REMOTESCRIPT
                        """
                    }
                }
            }
        }
    }
}