<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <meta http-equiv="X-UA-Compatible" content="ie=edge">
  <title>Document</title>
</head>
<body>
    <h3>this email from {{$mailData['sender_name']}}</h3>
    <h4>{{$mailData['sender_desc']}}</h4>
    <h4>Dear Mr/Mrs {{$mailData['receiver_name']}}</h4>
    <p> {{$mailData['message']}} </p>
</body>
</html>