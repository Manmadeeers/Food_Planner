const {Pool} = require('pg');

const pool = new Pool({
    host:process.env.DB_HOST,
    port:Number(process.env.DB_PORT),
    database:process.env.DB_NAME,
    user:process.env.DB_USER,
    password:process.env.DB_PASSWORD
});

pool.on('error',(err)=>{
    console.error("PostgreSQL poll error: ",err);
});

async function query(text,params=[]){
    return pool.query(text,params);
}

async function getClient(){
    return pool.connect();
}

module.exports={
    query,
    getClient,
    pool
};