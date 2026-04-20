import Constants from 'expo-constants';

export type AppEnv = 'dev' | 'qa' | 'stage' | 'prod';

interface AppConfig {
  appEnv: AppEnv;
  apiUrl: string;
  isDev: boolean;
  isQA: boolean;
  isStage: boolean;
  isProd: boolean;
}

const extra = Constants.expoConfig?.extra ?? {};

export const Config: AppConfig = {
  appEnv: (extra.appEnv as AppEnv) ?? 'dev',
  apiUrl: (extra.apiUrl as string) ?? '',
  isDev: extra.appEnv === 'dev',
  isQA: extra.appEnv === 'qa',
  isStage: extra.appEnv === 'stage',
  isProd: extra.appEnv === 'prod',
};
