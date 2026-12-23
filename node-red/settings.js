// Node-RED settings for the TAK-Esri integration.
//
// The install scripts copy this file to /var/lib/node-red/settings.js. Values that
// differ per server come from /etc/tak-esri/node-red.env (root-owned, mode 0600),
// which systemd loads before starting Node-RED as the unprivileged "nodered" user:
//
//   NODE_RED_ADMIN_USER=admin
//   NODE_RED_ADMIN_HASH=<bcrypt hash from `node-red admin hash-pw`>
//   NODE_RED_CREDENTIAL_SECRET=<random string, encrypts TLS keys stored in flows_cred.json>
//
// There is no default password: without a user and hash Node-RED refuses to start,
// so the editor is never reachable without a login.

const adminUser = process.env.NODE_RED_ADMIN_USER;
const adminHash = process.env.NODE_RED_ADMIN_HASH;
const credentialSecret = process.env.NODE_RED_CREDENTIAL_SECRET;

if (!adminUser || !adminHash || !/^\$2[aby]\$\d{2}\$/.test(adminHash)) {
    throw new Error("NODE_RED_ADMIN_USER and a bcrypt NODE_RED_ADMIN_HASH must be set " +
        "(see /etc/tak-esri/node-red.env). Refusing to start the editor without a login.");
}
if (!credentialSecret) {
    throw new Error("NODE_RED_CREDENTIAL_SECRET must be set (see /etc/tak-esri/node-red.env).");
}

// The flows build their file paths from this variable (set in /etc/tak-esri/tak-esri.env).
process.env.TAK_ESRI_DATA_DIR = process.env.TAK_ESRI_DATA_DIR || "/var/lib/tak-esri";

module.exports = {
    flowFile: "flows.json",
    credentialSecret: credentialSecret,
    uiPort: process.env.PORT || 1880,

    adminAuth: {
        type: "credentials",
        users: [{
            username: adminUser,
            password: adminHash,
            permissions: "*"
        }]
    },

    // Function nodes cannot load extra modules unless they are listed here.
    functionExternalModules: false,

    logging: {
        console: {
            level: "info",
            metrics: false,
            audit: false
        }
    },

    editorTheme: {
        projects: { enabled: false }
    }
};
