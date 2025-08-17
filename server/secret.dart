const realm = 'learning-realm';
const clientId = 'test-sso';
const secret = 'vndAjuArUBKBYCk3ql8EgQc9TKe5luuh';
const deeplinkMobile = 'com.belajar.sso.client';

const redirectUri = 'http://192.168.23.213:3000/auth/callback';
const keycloakBaseUrl =
    'http://192.168.23.213:8080/realms/$realm/protocol/openid-connect';

const keycloakIntrospectUrl = '$keycloakBaseUrl/token/introspect';
