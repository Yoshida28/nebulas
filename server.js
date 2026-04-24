const express = require('express')

const app = express()
const port = process.env.PORT || 3000

app.get('/', (_req, res) => {
  res.status(200).send('Nebulas is live')
})

app.get('/health', (_req, res) => {
  res.status(200).json({ status: 'ok' })
})

app.listen(port, () => {
  console.log(`Nebulas server listening on port ${port}`)
})
