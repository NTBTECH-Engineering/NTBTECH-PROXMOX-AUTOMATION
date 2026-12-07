
pipeline {
    agent any

    options {
        timestamps()
        skipDefaultCheckout(true)
        disableConcurrentBuilds()
        timeout(time: 10, unit: 'MINUTES')
    }

    environment {
        AWX_URL = 'https://ansible.example.com'
        AWX_TEMPLATE_ID = '42'
    }

    stages {
        stage('GitHub Checkout') {
            steps {
                git branch: 'main',
                    credentialsId: 'demo-github-credential',
                    url: 'https://github.com/example-organization/example-proxmox-automation.git'
            }
        }

        stage('Verify Repository') {
            steps {
                sh '''
                    git branch --show-current
                    git log -1 --oneline
                    test -f proxmox_health.yml
                    echo "Repository validation passed."
                '''
            }
        }

        stage('Launch and Monitor AWX Health Check') {
            steps {
                withCredentials([
                    string(
                        credentialsId: 'demo-awx-token',
                        variable: 'AWX_TOKEN'
                    )
                ]) {
                    sh '''
                        set +x
                        set -eu

                        response=$(mktemp)
                        trap 'rm -f "$response"' EXIT

                        echo "Launching AWX health check..."

                        curl --fail-with-body -sS \
                          -X POST \
                          -H "Authorization: Bearer $AWX_TOKEN" \
                          -H "Content-Type: application/json" \
                          -d '{}' \
                          -o "$response" \
                          "$AWX_URL/api/v2/job_templates/$AWX_TEMPLATE_ID/launch/"

                        job_id=$(python3 -c \
                          'import json,sys; print(json.load(open(sys.argv[1])).get("job",""))' \
                          "$response")

                        if [ -z "$job_id" ]; then
                            echo "AWX did not return a job ID."
                            exit 1
                        fi

                        echo "AWX Job ID: $job_id"

                        for attempt in $(seq 1 60); do
                            curl --fail-with-body -sS \
                              -H "Authorization: Bearer $AWX_TOKEN" \
                              -o "$response" \
                              "$AWX_URL/api/v2/jobs/$job_id/"

                            status=$(python3 -c \
                              'import json,sys; print(json.load(open(sys.argv[1]))["status"])' \
                              "$response")

                            echo "AWX job status: $status"

                            case "$status" in
                                successful)
                                    echo "AWX health check PASSED."
                                    exit 0
                                    ;;
                                failed|error|canceled)
                                    echo "AWX health check FAILED."
                                    exit 1
                                    ;;
                            esac

                            sleep 5
                        done

                        echo "Timed out waiting for AWX."
                        exit 1
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'NTBTECH CI/CD pipeline PASSED.'
        }
        failure {
            echo 'NTBTECH CI/CD pipeline FAILED.'
        }
    }
}

