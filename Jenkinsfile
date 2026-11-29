pipeline{
    agent any

    environment{
        AWS_REGION= "us-east-1"
        ECR_URL= "823564786042.dkr.ecr.ap-south-1.amazonaws.com"
        IMG_NAME= "my-app"
        EC2_USER="ubuntu"
        HOST="54.175.201.58"
    }

    options{
        timestamps()
        disableConcurrentBuilds()
    }

    stages{
        stage("check scm"){
            steps{
            checkout scm
            }
        }
        stage("build and push"){
            steps{
                withCredentials([usernamePassword(credentialsId: 'AWS_CREDENTIALS', passwordVariable: 'AWS_SECRET_ACCESS_KEY', usernameVariable: 'AWS_ACCESS_KEY_ID')]) {
                    sh '''
                        aws ecr get-login-password \
                        --region $region \
                        | docker login --username AWS \ 
                        --password-stdin $ecr_url

                        docker build -t $ECR_URL/$IMG_NAME:$BUILD_NUMBER .

                        docker push $ECR_URL/$IMG_NAME:$BUILD_NUMBER 
                            
                        '''
                    }         
            }
        }
        stage("deployement"){
            steps{
                sshagent(credentials:['my-app-key']){
                    sh '''
                        set -eu

                        IMAGE_URI="$ECR_URL/$IMG_NAME:$BUILD_NUMBER"

                        echo "Copying production Compose file..."

                        scp -o StrictHostKeyChecking=accept-new \
                            compose.yaml \
                            "$EC2_USER@$HOST:/tmp/compose.yaml"

                        echo "Deploying application on EC2..."

                        ssh -o StrictHostKeyChecking=accept-new \
                            "$EC2_USER@$HOST" \
                            "AWS_REGION='$AWS_REGION' ECR_URL='$ECR_URL' IMAGE_URI='$IMAGE_URI' bash -s" <<'REMOTE'

                        set -eu

                        echo "Creating application directory..."

                        sudo mkdir -p /opt/my-app

                        sudo chown ubuntu:ubuntu /opt/my-app

                        echo "Moving Compose file..."

                        mv /tmp/compose.yaml /opt/my-app/compose.yaml

                        cd /opt/my-app

                        echo "Logging into ECR..."

                        aws ecr get-login-password \
                            --region "$AWS_REGION" |
                        docker login \
                            --username AWS \
                            --password-stdin "$ECR_URL"
                        
                        echo "Pulling latest application image..."

                        export IMAGE_URI

                        docker compose \
                            -f compose.prod.yaml pull

                        echo "Starting production containers..."

                        docker compose \
                            -f compose.prod.yaml up -d --remove-orphans

                        echo "Deployment completed!"

                        docker compose -f compose.prod.yaml ps

                        REMOTE
                    
                    '''
                }
            }
        }

    }
     post {
        success {
            echo 'CI/CD pipeline completed successfully!'
        }

        failure {
            echo 'CI/CD pipeline failed. Check the console output.'
        }

        always {
            echo 'Jenkins pipeline execution finished.'
        }
    }
}
