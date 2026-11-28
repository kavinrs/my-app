pipeline{
    agent any

    environment{
        region= "ap-south-1"
        ecr_url= "823564786042.dkr.ecr.ap-south-1.amazonaws.com"
        img_name= "my-app"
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
                withCredentials([usernamePassword(credentialsId: 'AWS_CREDENTIALS', passwordVariable: 'AWS_ACCESS_KEY_ID', usernameVariable: 'AWS_SECRET_ACCESS_KEY')]) {
                    sh '''
                        aws ecr get-login-password \
                        --region $region \
                        | docker login --username AWS \ 
                        --password-stdin $ecr_url

                        docker build -t $ecr_url/$img_name:$BUILD_NUMBER .

                        docker push $ecr_url/$img_name:$BUILD_NUMBER 
                            
                        '''
                    }         
            }
        }

    }
}