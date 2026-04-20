const path = require('path');
require('dotenv').config({
  path: path.resolve(__dirname, `.env.${process.env.APP_ENV || 'dev'}`),
});

const ENV = process.env.APP_ENV || 'dev';

const flavors = {
  dev: {
    appName: 'Exclusif Provider Dev',
    bundleId: 'com.exclusifprovider.dev',
    androidPackage: 'com.exclusifprovider.dev',
    scheme: 'exclusif-provider-app-dev',
  },
  qa: {
    appName: 'Exclusif Provider QA',
    bundleId: 'com.exclusifprovider.qa',
    androidPackage: 'com.exclusifprovider.qa',
    scheme: 'exclusif-provider-app-qa',
  },
  stage: {
    appName: 'Exclusif Provider Stage',
    bundleId: 'com.exclusifprovider.stage',
    androidPackage: 'com.exclusifprovider.stage',
    scheme: 'exclusif-provider-app-stage',
  },
  prod: {
    appName: 'Exclusif Provider',
    bundleId: 'com.exclusifprovider',
    androidPackage: 'com.exclusifprovider',
    scheme: 'exclusif-provider-app',
  },
};

const flavor = flavors[ENV] || flavors.dev;

module.exports = {
  expo: {
    name: flavor.appName,
    slug: 'exclusif-provider-app',
    scheme: flavor.scheme,
    version: '1.0.0',
    orientation: 'portrait',
    icon: './assets/icon.png',
    userInterfaceStyle: 'light',
    newArchEnabled: true,

    splash: {
      image: './assets/splash-icon.png',
      resizeMode: 'contain',
      backgroundColor: '#ffffff',
    },

    ios: {
      bundleIdentifier: flavor.bundleId,
      supportsTablet: true,
    },

    android: {
      package: flavor.androidPackage,
      adaptiveIcon: {
        foregroundImage: './assets/adaptive-icon.png',
        backgroundColor: '#ffffff',
      },
      edgeToEdgeEnabled: true,
      predictiveBackGestureEnabled: false,
    },

    web: {
      favicon: './assets/favicon.png',
    },

    extra: {
      appEnv: ENV,
      apiUrl: process.env.EXPO_PUBLIC_API_URL,
    },
  },
};
