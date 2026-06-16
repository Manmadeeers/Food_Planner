require('./config/env')
const { createApp } = require('./app');

const PORT = Number(process.env.PORT || 4300);

const app = createApp();

app.listen(PORT,()=>{
    console.log(`Backend listening on http://localhost:${PORT}`);
});