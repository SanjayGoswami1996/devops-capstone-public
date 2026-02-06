pipeline {
    agent any

    parameters {
        string(name: 'IMAGE_TAG', defaultValue: 'latest', description: 'Tag for the Docker image')
        string(name: 'APP_HOST_IP', defaultValue: '10.0.X.X', description: 'Private IP of the App Server')
    }

    environment {
        AWS_ACCOUNT_ID = "669031107875"
        AWS_REGION     = "us-east-1"
        REPO_NAME      = "devops-capstone-node-app"
        ECR_URL        = "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
        AWS_CREDS_ID   = 'aws-ecr-creds'
        SSH_CREDS_ID   = 'app-host-ssh-key' 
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
                    // Authenticates and pushes to ECR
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
                        sh """
                        ssh -v -o StrictHostKeyChecking=no ubuntu@${params.APP_HOST_IP} << 'EOF'
                            # Login to ECR on the App Host
                            aws ecr get-login-password --region ${env.AWS_REGION} | docker login --username AWS --password-stdin ${env.ECR_URL}
                            
                            # Check for and stop/remove the old container if it exists
                            if [ \$(docker ps -aq -f name=node-app) ]; then
                                echo "Stopping and removing existing container..."
                                docker stop node-app
                                docker rm node-app
                            fi
                            
                            # Pull the updated image from ECR
                            docker pull ${env.ECR_URL}/${env.REPO_NAME}:${params.IMAGE_TAG}
                            
                            # Run the new container on port 8081
                            docker run -d --name node-app -p 8081:8081 ${env.ECR_URL}/${env.REPO_NAME}:${params.IMAGE_TAG}
                        EOF
                        """
                    }
                }
            }
        }
    }
}