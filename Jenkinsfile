pipeline {
    agent any

    environment {
        IMAGE_NAME         = 'takobas/demo_ci'
        CONTAINER_NAME     = 'demo_ci'
        HOST_PORT          = '8090'
        TELEGRAM_BOT_TOKEN = credentials('TELEGRAM_TOKEN')   // bot token from Jenkins Credentials
        TELEGRAM_CHAT_ID   = credentials('CHAT_ID')          // chat id from Jenkins Credentials
    }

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

    post {
        always {
            script {
                // currentResult is always set (SUCCESS / FAILURE / UNSTABLE / ABORTED)
                def message = currentBuild.currentResult == 'SUCCESS' ?
                    "✅ Build completed: ${env.JOB_NAME} #${env.BUILD_NUMBER}" :
                    "❌ Build ${currentBuild.currentResult}: ${env.JOB_NAME} #${env.BUILD_NUMBER}"
                // write message to file in UTF-8 so emoji are not broken
                writeFile file: 'tg_message.txt', text: message, encoding: 'UTF-8'
            }
            // single quotes: token is expanded by shell, not printed by Groovy
            // Telegram answer is printed to log: "ok":true or the error reason
            sh '''
                curl -s -X POST "https://api.telegram.org/bot$TELEGRAM_BOT_TOKEN/sendMessage" \
                    --data-urlencode "chat_id=$TELEGRAM_CHAT_ID" \
                    --data-urlencode "text@tg_message.txt" || true
                echo
            '''
        }
stage('Push to Docker Hub') {
    steps {
        withCredentials([usernamePassword(credentialsId: '10dc093b-3121-4a59-8371-0776508c08ee',
                usernameVariable: 'DH_USER', passwordVariable: 'DH_PASS')]) {
            sh '''
              echo "$DH_PASS" | docker login -u "$DH_USER" --password-stdin
              docker push $IMAGE:$BUILD_NUMBER
              docker push $IMAGE:latest
            '''
        }
    
