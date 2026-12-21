export type ProfileType = "personal" | "business";

export interface Currency {
  code: string;
  name: string;
  symbol: string;
  minor_unit: number;
  is_active: boolean;
}

export interface FinancialProfile {
  id: string;
  user_id: string;
  profile_type: ProfileType;
  name: string;
  business_name: string | null;
  base_currency: string;
  is_default: boolean;
  is_active: boolean;
  created_at: string;
  updated_at: string;
}

export interface UserSettings {
  default_currency: string;
  active_profile_type: ProfileType;
  theme: string;
  public_profile_enabled: boolean;
  email_notifications: boolean;
}

export interface User {
  id: string;
  email: string;
  full_name: string;
  is_active: boolean;
  is_verified: boolean;
  created_at: string;
  updated_at: string;
  profiles: FinancialProfile[];
  settings: UserSettings | null;
}

export interface TokenPair {
  access_token: string;
  refresh_token: string;
  token_type: string;
  expires_in: number;
}

export interface AuthResponse {
  tokens: TokenPair;
  user: User;
}

export interface HealthStatus {
  status: string;
  service: string;
  tagline: string;
  version: string;
  environment: string;
  database: string;
  default_currency: string;
  timestamp: string;
}

export interface RegisterPayload {
  email: string;
  full_name: string;
  password: string;
  base_currency: string;
  business_name?: string;
}

export interface LoginPayload {
  email: string;
  password: string;
}
