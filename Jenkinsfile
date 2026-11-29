pipeline {
    agent any

    environment {
        DOCKERHUB_USER = 'sitaramkesharimahapatra'
        IMAGE_NAME     = "${DOCKERHUB_USER}/lms-app"
        APP_SERVERS    = '10.0.2.10 10.0.2.11'
    }

    triggers {
        githubPush()
    }

    stages {
        stage('Checkout Code') {
            steps {
                checkout scm
            }
        }

        stage('Build Docker Image') {
            steps {
                sh 'docker build -t $IMAGE_NAME:$BUILD_NUMBER -t $IMAGE_NAME:latest .'
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'dockerhub-creds',
                                 usernameVariable: 'DH_USER', passwordVariable: 'DH_PASS')]) {
                    sh '''
                        echo "$DH_PASS" | docker login -u "$DH_USER" --password-stdin
                        docker push $IMAGE_NAME:$BUILD_NUMBER
                        docker push $IMAGE_NAME:latest
                    '''
                }
            }
        }

        stage('Deploy to App Servers') {
            steps {
                sh '''
                    for SERVER in $APP_SERVERS; do
                      echo "===== Deploying to $SERVER ====="
                      ssh -o StrictHostKeyChecking=no ubuntu@$SERVER "
                        docker pull $IMAGE_NAME:$BUILD_NUMBER &&
                        (docker rm -f lms-app || true) &&
                        docker run -d --name lms-app --restart always --hostname \\$(hostname) -p 8080:80 $IMAGE_NAME:$BUILD_NUMBER &&
                        docker ps --filter name=lms-app
                      "
                    done
                '''
            }
        }
    }

    post {
        always  { sh 'docker logout || true' }
        success { echo 'LMS deployed successfully to both application servers!' }
        failure { echo 'Pipeline failed - check the stage logs above.' }
    }
}
