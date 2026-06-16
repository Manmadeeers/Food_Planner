const express = require('express');



function createApp() {
    const app = express();

    app.use((req, res, next) => {
        res.setHeader("Access-Control-Allow-Origin", "*");
        res.setHeader("Access-Control-Allow-Methods", "GET,POST,PATCH,DELETE,OPTIONS");
        res.setHeader("Access-Control-Allow-Headers", "Authorization, Content-Type");

        if(req.method=='OPTIONS'){
            return res.status(204).send();
        }

        return next();
    });



    return app;
}


module.exports = {
    createApp
}