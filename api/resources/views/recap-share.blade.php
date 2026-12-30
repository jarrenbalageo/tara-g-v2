<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    @if (($share['share_card_status'] ?? null) === 'pending')
        <meta http-equiv="refresh" content="3">
    @endif
    <title>Quarterly recap · taraG</title>
    <style>
        body { margin: 0; min-height: 100vh; display: grid; place-items: center; background: #F4F0ED; color: #12110E; font: 500 20px/1.3 Inter, Helvetica, Arial, sans-serif; }
        svg { display: block; width: min(100vw, 80vh); height: auto; }
        p { padding: 24px; text-align: center; }
    </style>
</head>
<body>
    @if ($share === null)
        <p>This recap is no longer available.</p>
    @elseif ($share['share_card_svg'] !== null)
        {!! $share['share_card_svg'] !!}
    @elseif ($share['share_card_status'] === 'pending')
        <p>Preparing this recap…</p>
    @else
        <p>This recap could not be prepared.</p>
    @endif
</body>
</html>
