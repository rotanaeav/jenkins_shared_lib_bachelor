<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Trivy Security Report</title>
    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            padding: 30px;
            background: #f4f6f9;
            color: #263238;
            font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Arial, sans-serif;
        }

        .container {
            max-width: 1400px;
            margin: auto;
        }

        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            background: linear-gradient(135deg, #172554 0%, #1e3a8a 100%);
            color: white;
            padding: 25px 30px;
            border-radius: 10px;
            margin-bottom: 25px;
            box-shadow: 0 4px 12px rgba(23, 37, 84, 0.15);
        }

        .header h1 {
            margin: 0 0 6px;
            font-size: 24px;
        }

        .header p {
            margin: 0;
            color: #cbd5e1;
            font-size: 14px;
        }

        .badge {
            background: #2563eb;
            padding: 8px 16px;
            border-radius: 20px;
            font-size: 13px;
            font-weight: 600;
            letter-spacing: 0.3px;
        }

        .grid {
            display: grid;
            grid-template-columns: 2fr 1fr;
            gap: 25px;
            margin-bottom: 25px;
        }

        .summary,
        .result {
            background: white;
            padding: 25px;
            border-radius: 10px;
            box-shadow: 0 2px 8px rgba(0, 0, 0, 0.06);
        }

        .result {
            margin-bottom: 25px;
        }

        .summary h2,
        .result h2 {
            margin-top: 0;
            margin-bottom: 14px;
            color: #172554;
            font-size: 18px;
        }

        .meta-row {
            margin: 8px 0;
            font-size: 14px;
        }

        .meta-row code {
            background: #f1f5f9;
            padding: 3px 8px;
            border-radius: 5px;
            color: #0f172a;
            font-size: 13px;
        }

        .total {
            display: flex;
            align-items: baseline;
            gap: 12px;
            margin-top: 10px;
        }

        .total strong {
            font-size: 40px;
            line-height: 1;
        }

        .total strong.has-vulns {
            color: #dc2626;
        }

        .total strong.clean {
            color: #15803d;
        }

        .total span {
            color: #64748b;
            font-size: 14px;
        }

        .muted {
            color: #64748b;
            font-size: 13px;
            margin-top: -8px;
            margin-bottom: 16px;
        }

        .table-wrapper {
            overflow-x: auto;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 10px;
            font-size: 13px;
        }

        th {
            background: #e2e8f0;
            color: #334155;
            text-align: left;
            padding: 12px 14px;
            font-weight: 600;
        }

        td {
            padding: 12px 14px;
            border-bottom: 1px solid #e2e8f0;
            vertical-align: top;
        }

        tr:hover {
            background: #f8fafc;
        }

        a {
            color: #2563eb;
            text-decoration: none;
            font-weight: 600;
        }

        a:hover {
            text-decoration: underline;
        }

        .severity {
            display: inline-block;
            padding: 4px 10px;
            border-radius: 5px;
            font-size: 11px;
            font-weight: bold;
            color: white;
            text-transform: uppercase;
        }

        .CRITICAL { background: #991b1b; }
        .HIGH     { background: #dc2626; }
        .MEDIUM   { background: #ea580c; }
        .LOW      { background: #ca8a04; }
        .UNKNOWN  { background: #64748b; }

        .success-box {
            background: #f0fdf4;
            border: 1px solid #bbf7d0;
            color: #15803d;
            padding: 14px 18px;
            border-radius: 8px;
            font-weight: 600;
            font-size: 14px;
        }

        footer {
            text-align: center;
            color: #64748b;
            font-size: 12px;
            padding: 20px;
        }

        @media (max-width: 768px) {
            body {
                padding: 12px;
            }
            .grid {
                grid-template-columns: 1fr;
            }
            .header {
                flex-direction: column;
                align-items: flex-start;
                gap: 15px;
            }
        }
    </style>
</head>
<body>
    {{- $total := 0 }}
    {{- range . }}
        {{- $total = add $total (len .Vulnerabilities) }}
    {{- end }}

    <div class="container">
        <header class="header">
            <div>
                <h1>Trivy Security Report</h1>
                <p>Container Vulnerability Assessment</p>
            </div>
            <span class="badge">Security Scan</span>
        </header>

        <div class="grid">
            <section class="summary">
                <h2>Scan Summary</h2>
                {{- if gt (len .) 0 }}
                <p class="meta-row"><strong>Primary Target:</strong> <code>{{ (index . 0).Target }}</code></p>
                <p class="meta-row"><strong>Target Type:</strong> {{ (index . 0).Type }} ({{ (index . 0).Class }})</p>
                {{- end }}
                <p class="meta-row"><strong>Report Generated:</strong> {{ now }}</p>
            </section>

            <section class="summary">
                <h2>Vulnerability Overview</h2>
                <div class="total">
                    <strong class="{{ if gt $total 0 }}has-vulns{{ else }}clean{{ end }}">{{ $total }}</strong>
                    <span>Total vulnerabilities</span>
                </div>
            </section>
        </div>

        {{- if eq (len .) 0 }}
        <section class="result">
            <div class="success-box">No scannable targets or vulnerabilities detected in this artifact.</div>
        </section>
        {{- end }}

        {{- range . }}
        <section class="result">
            <h2>{{ .Target }}</h2>
            <p class="muted">{{ .Class }} / {{ .Type }}</p>

            {{- if .Vulnerabilities }}
            <div class="table-wrapper">
                <table>
                    <thead>
                        <tr>
                            <th>Severity</th>
                            <th>Vulnerability ID</th>
                            <th>Package</th>
                            <th>Installed</th>
                            <th>Fixed Version</th>
                            <th>Title</th>
                        </tr>
                    </thead>
                    <tbody>
                        {{- range .Vulnerabilities }}
                        <tr>
                            <td>
                                <span class="severity {{ .Severity }}">
                                    {{ .Severity }}
                                </span>
                            </td>
                            <td>
                                {{- if .PrimaryURL }}
                                <a href="{{ .PrimaryURL }}" target="_blank" rel="noopener noreferrer">
                                    {{ .VulnerabilityID }}
                                </a>
                                {{- else }}
                                {{ .VulnerabilityID }}
                                {{- end }}
                            </td>
                            <td><code>{{ .PkgName }}</code></td>
                            <td>{{ .InstalledVersion }}</td>
                            <td>{{ .FixedVersion }}</td>
                            <td>{{ .Title }}</td>
                        </tr>
                        {{- end }}
                    </tbody>
                </table>
            </div>
            {{- else }}
            <div class="success-box">✓ No vulnerabilities found in this target.</div>
            {{- end }}
        </section>
        {{- end }}

        <footer>
            Generated by Rotana Eav
        </footer>
    </div>
</body>
</html>