module.exports = {
    flowFile: "flows.json",
    flowFilePretty: true,
    uiPort: 1880,

    adminAuth: {
        type: "credentials",
        users: [{
            username: process.env.NODE_RED_ADMIN_USER,
            password: process.env.NODE_RED_ADMIN_HASH,
            permissions: "*"
        }]
    },

    httpNodeAuth: {
        user: process.env.NODE_RED_DASHBOARD_USER,
        pass: process.env.NODE_RED_DASHBOARD_HASH
    }
};