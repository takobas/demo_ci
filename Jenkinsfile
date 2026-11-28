pipeline {
    agent any

    environment {
        IMAGE_NAME     = 'takobas/demo_ci'
        CONTAINER_NAME = 'demo_ci' 
        HOST_PORT      = '8082'        

    stages {
        stage('Build image') {
            steps {
                echo 'Building image ...'
                sh 'docker build -t "$IMAGE_NAME:$BUILD_NUMBER" .'
            }
        }

        stage('Deploy') {
            steps {
                echo 'Deploying site ...'
                sh '''
                    docker stop "$CONTAINER_NAME" || true
                    docker rm "$CONTAINER_NAME" || true
                    docker run -d --name "$CONTAINER_NAME" --restart=always \
                        -p "$HOST_PORT:80" "$IMAGE_NAME:$BUILD_NUMBER"
                '''
            }
        }

        stage('Check') {
            steps {
                echo 'Checking that site responds ...'
                sh 'curl -fsS --retry 5 --retry-all-errors --retry-delay 2 -o /dev/null "http://localhost:$HOST_PORT/"'
            }
        }
    }
}
