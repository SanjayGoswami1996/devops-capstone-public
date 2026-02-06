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
                // Pulls code from your GitHub repo
                checkout scm
            }
        }

        stage('Stage 2: Build & Publish') { 
            steps {
                script {
                    // Authenticates with ECR and handles image lifecycle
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
                    // Uses the 'ubuntu' SSH credential to log into the private App Host
                    sshagent([env.SSH_CREDS_ID]) {
                        sh """
                        ssh -o StrictHostKeyChecking=no ubuntu@${params.APP_HOST_IP} << 'EOF'
                            # 1. Login to ECR on the App Host using instance IAM role/credentials
                            aws ecr get-login-password --region ${env.AWS_REGION} | sudo docker login --username AWS --password-stdin ${env.ECR_URL}
                            
                            # 2. Cleanup: Stop and remove existing container if it exists
                            if [ \$(sudo docker ps -aq -f name=node-app) ]; then
                                echo "Stopping and removing existing container..."
                                sudo docker stop node-app
                                sudo docker rm node-app
                            fi

                            # 3. Cleanup: Remove the old image to save space
                            sudo docker rmi ${env.ECR_URL}/${env.REPO_NAME}:${params.IMAGE_TAG} || true
                            
                            # 4. Pull the newly built image
                            sudo docker pull ${env.ECR_URL}/${env.REPO_NAME}:${params.IMAGE_TAG}
                            
                            # 5. Run the container on port 8081
                            echo "Starting new container on port 8081..."
                            sudo docker run -d --name node-app -p 8081:8081 ${env.ECR_URL}/${env.REPO_NAME}:${params.IMAGE_TAG}
                        EOF
                        """
                    }
                }
            }
        }
    }
}