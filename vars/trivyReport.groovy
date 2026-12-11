
// vars/trivyReport.groovy

def call(Map config = [:]) {

    def image = config.image
    def trivyImage = config.trivyImage ?: 'aquasec/trivy:latest'
    def severity = config.severity ?: 'CRITICAL,HIGH'

    if (!image) {
        error "Trivy image is required!"
    }

    // Create report directories
    sh 'mkdir -p trivy-templates'

    // Load resources from the shared library
    writeFile(
        file: 'trivy-templates/html.tpl',
        text: libraryResource('dev/rotana/trivy/html.tpl')
    )

    writeFile(
        file: 'trivy-report.css',
        text: libraryResource('dev/rotana/trivy/trivy-report.css')
    )

    echo "Generating Trivy reports for ${image}"

    // Generate JSON and HTML reports
    withEnv([
        "SCAN_IMAGE=${image}",
        "TRIVY_IMAGE=${trivyImage}",
        "TRIVY_SEVERITY=${severity}"
    ]) {
        def scanStatus = sh(
            returnStatus: true,
            script: '''
                set +e

                echo "Generating Trivy JSON report..."

                docker run --rm \
                    -v /var/run/docker.sock:/var/run/docker.sock \
                    -v trivy-cache:/root/.cache/ \
                    -v "$PWD:/workspace" \
                    -w /workspace \
                    "$TRIVY_IMAGE" image \
                    --scanners vuln \
                    --severity "$TRIVY_SEVERITY" \
                    --ignore-unfixed \
                    --exit-code 1 \
                    --format json \
                    --output trivy-report.json \
                    "$SCAN_IMAGE"

                SCAN_STATUS=$?

                echo "Generating Trivy HTML report..."

                docker run --rm \
                    -v /var/run/docker.sock:/var/run/docker.sock \
                    -v trivy-cache:/root/.cache/ \
                    -v "$PWD:/workspace" \
                    -w /workspace \
                    "$TRIVY_IMAGE" image \
                    --scanners vuln \
                    --severity "$TRIVY_SEVERITY" \
                    --ignore-unfixed \
                    --format template \
                    --template "@/workspace/trivy-templates/html.tpl" \
                    --output trivy-report.html \
                    "$SCAN_IMAGE"

                HTML_STATUS=$?

                if [ "$HTML_STATUS" -ne 0 ]; then
                    exit "$HTML_STATUS"
                fi

                exit "$SCAN_STATUS"
            '''
        )

        if (scanStatus != 0) {
            error "Trivy scan failed or detected vulnerabilities. Check trivy-report.html and trivy-report.json."
        }
    }

    echo "Trivy reports generated successfully!"
}
