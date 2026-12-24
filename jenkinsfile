
pipeline {
    agent any

    environment {
        DOCKER_IMAGE = 'smharsha13/mywebapp'
        IMAGE_TAG = "${BUILD_NUMBER}"
    }

    stages {

        stage('Checkout') {
            steps {
                git branch: 'master',
                    url: 'https://github.com/HARSHAVARDHINISM/CICD_pipeline'
            }
        }

        stage('Build Docker Image') {
            steps {
                sh '''
                    docker build -t $DOCKER_IMAGE:$IMAGE_TAG .
                '''
            }
        }

        stage('Login to Docker Hub') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-creds',
                        usernameVariable: 'DOCKER_USER',
                        passwordVariable: 'DOCKER_PASS'
                    )
                ]) {
                    sh '''
                        echo "$DOCKER_PASS" | docker login \
                            -u "$DOCKER_USER" --password-stdin
                    '''
                }
            }
        }

        stage('Push Docker Image') {
            steps {
                sh '''
                    docker push $DOCKER_IMAGE:$IMAGE_TAG
                    docker tag $DOCKER_IMAGE:$IMAGE_TAG $DOCKER_IMAGE:latest
                    docker push $DOCKER_IMAGE:latest
                '''
            }
        }

        stage('Update Helm Values and Push to GitHub') {
            steps {
                withCredentials([
                    gitUsernamePassword(
                        credentialsId: 'githubconnect',
                        gitToolName: 'Default'
                    )
                ]) {
                    sh '''
                        # Update the Helm image tag
                        sed -i '/^image:/,/^[^ ]/ s/^  tag:.*/  tag: "'"$BUILD_NUMBER"'"/' my-httpd-app/values.yaml

                        # Configure Git identity
                        git config user.name "Jenkins"
                        git config user.email "jenkins@localhost"

                        # Commit and push the updated Helm values
                        git add my-httpd-app/values.yaml

                        if git diff --cached --quiet; then
                            echo "No Helm values changes to commit"
                        else
                            git commit -m "Update image tag to ${BUILD_NUMBER} [skip ci]"
                            git push origin HEAD:master
                        fi
                    '''
                }
            }
        }
    }

    post {
        always {
            sh 'docker logout || true'
            echo 'Jenkins pipeline completed.'
        }
    }
}
