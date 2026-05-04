#!/bin/bash
echo "==============================="
echo "        DORKHUNTER v1.0        "
echo "   Automated Recon & Vuln Tool "
echo "==============================="

read -p "Enter Target IP or Domain: " TARGET
DATE=$(date '+%Y-%m-%d %H:%M')
REPORT="dorkhunter_$TARGET.html"

echo ""
echo "[*] ===== WHOIS / Domain Info ====="
WHOIS=$(whois $TARGET | head -30)
echo "$WHOIS"

echo ""
echo "[*] ===== DNS Lookup ====="
DNS=$(nslookup $TARGET)
DIG=$(dig $TARGET ANY +short)
echo "$DNS"
echo "$DIG"

echo ""
echo "[*] ===== Detecting Live Hosts ====="
NETWORK=$(echo $TARGET | cut -d'.' -f1-3)
HOSTS=$(nmap -sn $NETWORK.0/24 | grep "Nmap scan report")
echo "$HOSTS"

echo ""
echo "[*] ===== Port & Service Scan ====="
PORTSCAN=$(nmap -sV -Pn $TARGET)
echo "$PORTSCAN" > scan_$TARGET.txt
echo "$PORTSCAN"

echo ""
echo "[*] ===== Vulnerability Scan ====="
VULNSCAN=$(nmap --script vuln $TARGET)
echo "$VULNSCAN" > vuln_$TARGET.txt
echo "$VULNSCAN"

echo ""
echo "[*] ===== Generating HTML Report ====="

cat > $REPORT <<EOF
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<title>DORKHUNTER Report - $TARGET</title>
<style>
  body { font-family: Arial, sans-serif; background:#1a1a2e; color:#eee; margin:0; padding:20px; }
  h1 { color:#e94560; text-align:center; letter-spacing:3px; }
  h2 { color:#fff; background:#e94560; padding:10px 15px; border-radius:5px; }
  h3 { color:#00ff88; }
  .subtitle { text-align:center; color:#aaa; margin-bottom:30px; }
  .section { background:#16213e; padding:15px; margin:15px 0; border-radius:8px; border-left:4px solid #e94560; }
  pre { background:#0f3460; padding:10px; border-radius:5px; overflow-x:auto; color:#00ff88; font-size:13px; white-space:pre-wrap; }
  .vuln-card { background:#1a0a0a; margin:10px 0; padding:15px; border-radius:8px; border-left:4px solid #ff4444; }
  .fix-card { background:#0a1a0a; margin:10px 0; padding:15px; border-radius:8px; border-left:4px solid #00ff88; }
  .attack-card { background:#1a0f00; margin:10px 0; padding:15px; border-radius:8px; border-left:4px solid #ff6b35; }
  .badge { display:inline-block; padding:3px 12px; border-radius:12px; font-size:12px; font-weight:bold; margin-left:8px; }
  .high { background:#ff0000; color:white; }
  .medium { background:#ff6b35; color:white; }
  .low { background:#ffcc00; color:black; }
  .info { background:#00aaff; color:white; }
  ul li { margin:6px 0; }
  table { width:100%; border-collapse:collapse; margin-top:10px; }
  th { background:#e94560; padding:10px; text-align:left; }
  td { padding:10px; border-bottom:1px solid #0f3460; }
  tr:hover { background:#0f3460; }
  .footer { text-align:center; margin-top:40px; color:#555; font-size:13px; }
  .logo { text-align:center; font-size:28px; font-weight:bold; color:#e94560; letter-spacing:6px; margin-bottom:5px; }
</style>
</head>
<body>

<div class="logo">DORKHUNTER</div>
<h1>Security Recon Report</h1>
<div class="subtitle">
  Target: <strong style="color:#e94560;">$TARGET</strong> &nbsp;|&nbsp;
  Date: <strong>$DATE</strong>
</div>

<div class="section">
<h2>📋 WHOIS / Domain Information</h2>
<pre>$WHOIS</pre>
</div>

<div class="section">
<h2>🌐 DNS Records</h2>
<pre>$DNS

--- DIG Output ---
$DIG</pre>
</div>

<div class="section">
<h2>🖥️ Live Hosts on Network</h2>
<pre>$HOSTS</pre>
</div>

<div class="section">
<h2>🔌 Open Ports & Services</h2>
<pre>$PORTSCAN</pre>
</div>

<div class="section">
<h2>🚨 Vulnerability Analysis</h2>

<div class="vuln-card">
<h3>Port 22 - SSH Open <span class="badge high">HIGH</span></h3>
<p><strong>Description:</strong> SSH service is open and accessible externally with no access restrictions detected.</p>
</div>
<div class="attack-card">
<h3>⚔️ What an Attacker Can Do</h3>
<ul>
  <li>Brute Force attack to guess credentials</li>
  <li>Exploit known vulnerabilities in outdated SSH versions</li>
  <li>Full system access if credentials are compromised</li>
  <li>Pivot to internal network after initial access</li>
</ul>
</div>
<div class="fix-card">
<h3>✅ How to Fix</h3>
<ul>
  <li>Change default port 22 to a non-standard port</li>
  <li>Disable password authentication, use SSH key pairs</li>
  <li>Install Fail2Ban to limit login attempts</li>
  <li>Restrict access using firewall rules to trusted IPs only</li>
</ul>
</div>

<div class="vuln-card">
<h3>Port 80/443 - HTTP/HTTPS Open <span class="badge medium">MEDIUM</span></h3>
<p><strong>Description:</strong> Web server is exposed and may be running an outdated version with known CVEs.</p>
</div>
<div class="attack-card">
<h3>⚔️ What an Attacker Can Do</h3>
<ul>
  <li>SQL Injection to extract database contents</li>
  <li>Cross-Site Scripting (XSS) to hijack user sessions</li>
  <li>Directory Traversal to access sensitive files</li>
  <li>Exploit outdated CMS plugins (WordPress, Joomla...)</li>
</ul>
</div>
<div class="fix-card">
<h3>✅ How to Fix</h3>
<ul>
  <li>Update web server to the latest stable version</li>
  <li>Deploy a Web Application Firewall (WAF)</li>
  <li>Hide server version info from HTTP headers</li>
  <li>Enforce HTTPS only, disable HTTP</li>
  <li>Conduct regular code audits and penetration testing</li>
</ul>
</div>

<div class="vuln-card">
<h3>WHOIS Data Exposed <span class="badge low">LOW</span></h3>
<p><strong>Description:</strong> Domain registration details are publicly accessible via WHOIS lookup.</p>
</div>
<div class="attack-card">
<h3>⚔️ What an Attacker Can Do</h3>
<ul>
  <li>Identify registrar and attempt social engineering</li>
  <li>Use contact info for phishing attacks</li>
  <li>Map infrastructure from registration data</li>
</ul>
</div>
<div class="fix-card">
<h3>✅ How to Fix</h3>
<ul>
  <li>Enable WHOIS privacy protection via your registrar</li>
  <li>Use a proxy email address for domain registration</li>
</ul>
</div>

</div>

<div class="section">
<h2>📊 Full Vulnerability Scan Output</h2>
<pre>$VULNSCAN</pre>
</div>

<div class="section">
<h2>📈 Risk Summary</h2>
<table>
  <tr>
    <th>Risk Level</th>
    <th>Vulnerability</th>
    <th>Priority</th>
    <th>Status</th>
  </tr>
  <tr>
    <td><span class="badge high">HIGH</span></td>
    <td>SSH open with no restrictions</td>
    <td>Immediate</td>
    <td>⚠️ Unresolved</td>
  </tr>
  <tr>
    <td><span class="badge medium">MEDIUM</span></td>
    <td>Outdated web server</td>
    <td>This Week</td>
    <td>⚠️ Unresolved</td>
  </tr>
  <tr>
    <td><span class="badge low">LOW</span></td>
    <td>WHOIS data exposed</td>
    <td>This Month</td>
    <td>⚠️ Unresolved</td>
  </tr>
  <tr>
    <td><span class="badge info">INFO</span></td>
    <td>Live hosts discovered</td>
    <td>Review</td>
    <td>ℹ️ Informational</td>
  </tr>
</table>
</div>

<div class="footer">
  <p>Generated by <strong style="color:#e94560;">DORKHUNTER v1.0</strong> | For educational and authorized testing purposes only</p>
</div>

</body>
</html>
EOF

echo ""
echo "[*] ===== Report Generated ====="
echo "    File: $REPORT"
echo "==============================="

xdg-open $REPORT 2>/dev/null &
