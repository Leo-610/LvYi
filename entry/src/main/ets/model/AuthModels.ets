export interface AuthUser {
  id: string;
  email: string;
  nickname: string;
}

export interface AuthSession {
  accessToken: string;
  refreshToken: string;
  user: AuthUser;
}

export interface AuthResult {
  success: boolean;
  message: string;
  needVerify?: boolean;
  email?: string;
}

export class AuthHttpResponse {
  code: number = 0;
  body: string = '';
}
