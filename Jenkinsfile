pipeline {
    agent any

    environment {
        IMAGE_NAME         = 'takos282/demo_ci'
        CONTAINER_NAME     = 'demo_ci'
        HOST_PORT          = '8090'
        TELEGRAM_BOT_TOKEN = credentials('TELEGRAM_TOKEN')
        TELEGRAM_CHAT_ID   = credentials('CHAT_ID')
    }

    stages {
        stage('Build image') {
            steps {
                sh 'docker build -t "$IMAGE_NAME:$BUILD_NUMBER" -t "$IMAGE_NAME:latest" .'
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([usernamePassword(credentialsId: '10dc093b-3121-4a59-8371-0776508c08ee',
                        usernameVariable: 'DH_USER', passwordVariable: 'DH_PASS')]) {
                    sh '''
                        echo "$DH_PASS" | docker login -u "$DH_USER" --password-stdin
                        docker push "$IMAGE_NAME:$BUILD_NUMBER"
                        docker push "$IMAGE_NAME:latest"
                        docker logout
                    '''
                }
            }
        }

        stage('Deploy') {
            steps {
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
                sh 'curl -fsS --retry 5 --retry-all-errors --retry-delay 2 -o /dev/null "http://localhost:$HOST_PORT/"'
            }
        }
    }

    post {
        always {
            script {
                def message = currentBuild.currentResult == 'SUCCESS' ?
                    "✅ Build completed: ${env.JOB_NAME} #${env.BUILD_NUMBER}" :
                    "❌ Build ${currentBuild.currentResult}: ${env.JOB_NAME} #${env.BUILD_NUMBER}"
                writeFile file: 'tg_message.txt', text: message, encoding: 'UTF-8'
            }
            sh '''
                curl -s -X POST "https://api.telegram.org/bot$TELEGRAM_BOT_TOKEN/sendMessage" \
                    --data-urlencode "chat_id=$TELEGRAM_CHAT_ID" \
                    --data-urlencode "text@tg_message.txt" || true
            '''
        }
    }
}
