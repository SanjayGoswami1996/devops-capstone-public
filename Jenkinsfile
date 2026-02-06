pipeline {
    agent any

    // Guideline: Make use of variables and parameters
    parameters {
        string(name: 'IMAGE_TAG', defaultValue: 'latest', description: 'Tag for the Docker image')
    }

    environment {
        AWS_ACCOUNT_ID = "669031107875"
        AWS_REGION     = "us-east-1"
        REPO_NAME      = "devops-capstone-node-app"
        ECR_URL        = "${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com"
        // This ID must match the Credential ID you created in Jenkins for AWS
        AWS_CREDS_ID   = 'aws-ecr-creds' 
    }

    stages {
        // Stage 1: Checkout the repository containing Dockerfile and app code
        stage('Stage 1: Checkout') { 
            steps {
                checkout scm 
            }
        }

        // Stage 2: Build docker image and publish to ECR
        // Guideline Hint: docker-workflow plugin logic
        stage('Stage 2: Build & Publish') { 
            steps {
                script {
                    // docker.withRegistry handles the ECR login/authentication automatically
                    docker.withRegistry("https://${ECR_URL}", "ecr:${AWS_REGION}:${AWS_CREDS_ID}") {
                        
                        echo "Building image: ${ECR_URL}/${REPO_NAME}:${params.IMAGE_TAG}"
                        def nodeAppImage = docker.build("${ECR_URL}/${REPO_NAME}:${params.IMAGE_TAG}")
                        
                        echo "Pushing image to ECR..."
                        nodeAppImage.push()
                    }
                }
            }
        }
    }
}