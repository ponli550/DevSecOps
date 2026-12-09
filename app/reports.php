<?php
// Lists reports/ in the data bucket using the instance role. The role allows reports/ only.
$out = shell_exec('aws s3 ls s3://ccs-mecs1000-data-0001/reports/ 2>&1');
?>
<!doctype html>
<meta charset="utf-8">
<title>reports</title>
<h1>reports</h1>
<pre><?= htmlspecialchars($out ?? '') ?></pre>
<p><a href="/">back</a></p>
