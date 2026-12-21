import type {
  AuthResponse,
  Currency,
  FinancialProfile,
  HealthStatus,
  LoginPayload,
  RegisterPayload,
  TokenPair,
  User,
} from "@/types/api";

const API_BASE_URL =
  process.env.NEXT_PUBLIC_API_BASE_URL?.replace(/\/$/, "") ?? "/api/v1";

const ACCESS_TOKEN_KEY = "moneymap_access_token";
const REFRESH_TOKEN_KEY = "moneymap_refresh_token";
const ACTIVE_PROFILE_KEY = "moneymap_active_profile_type";

export class ApiError extends Error {
  status: number;
  detail: string;

  constructor(status: number, detail: string) {
    super(detail);
    this.status = status;
    this.detail = detail;
  }
}

export function getStoredTokens(): { accessToken: string | null; refreshToken: string | null } {
  if (typeof window === "undefined") {
    return { accessToken: null, refreshToken: null };
  }
  return {
    accessToken: window.localStorage.getItem(ACCESS_TOKEN_KEY),
    refreshToken: window.localStorage.getItem(REFRESH_TOKEN_KEY),
  };
}

export function storeTokens(tokens: TokenPair): void {
  if (typeof window === "undefined") return;
  window.localStorage.setItem(ACCESS_TOKEN_KEY, tokens.access_token);
  window.localStorage.setItem(REFRESH_TOKEN_KEY, tokens.refresh_token);
}

export function clearStoredTokens(): void {
  if (typeof window === "undefined") return;
  window.localStorage.removeItem(ACCESS_TOKEN_KEY);
  window.localStorage.removeItem(REFRESH_TOKEN_KEY);
}

export function getStoredActiveProfileType(): "personal" | "business" {
  if (typeof window === "undefined") return "personal";
  const value = window.localStorage.getItem(ACTIVE_PROFILE_KEY);
  return value === "business" ? "business" : "personal";
}

export function setStoredActiveProfileType(profileType: "personal" | "business"): void {
  if (typeof window === "undefined") return;
  window.localStorage.setItem(ACTIVE_PROFILE_KEY, profileType);
}

async function request<T>(
  path: string,
  options: RequestInit = {},
  accessToken?: string | null,
): Promise<T> {
  const headers = new Headers(options.headers);
  if (!headers.has("Content-Type") && options.body) {
    headers.set("Content-Type", "application/json");
  }
  if (accessToken) {
    headers.set("Authorization", `Bearer ${accessToken}`);
  }

  const response = await fetch(`${API_BASE_URL}${path}`, {
    ...options,
    headers,
    cache: "no-store",
  });

  if (!response.ok) {
    let detail = `Request failed with status ${response.status}`;
    try {
      const errorBody = await response.json();
      if (typeof errorBody?.detail === "string") {
        detail = errorBody.detail;
      } else if (Array.isArray(errorBody?.detail) && errorBody.detail.length > 0) {
        detail = errorBody.detail.map((item: { msg?: string }) => item.msg ?? "Validation error").join(" ");
      }
    } catch {
      // keep default detail
    }
    throw new ApiError(response.status, detail);
  }

  return (await response.json()) as T;
}

export const apiClient = {
  getHealth(): Promise<HealthStatus> {
    return request<HealthStatus>("/health");
  },

  listCurrencies(): Promise<Currency[]> {
    return request<Currency[]>("/currencies");
  },

  register(payload: RegisterPayload): Promise<AuthResponse> {
    return request<AuthResponse>("/auth/register", {
      method: "POST",
      body: JSON.stringify(payload),
    });
  },

  login(payload: LoginPayload): Promise<AuthResponse> {
    return request<AuthResponse>("/auth/login", {
      method: "POST",
      body: JSON.stringify(payload),
    });
  },

  refresh(refreshToken: string): Promise<TokenPair> {
    return request<TokenPair>("/auth/refresh", {
      method: "POST",
      body: JSON.stringify({ refresh_token: refreshToken }),
    });
  },

  logout(accessToken: string): Promise<{ message: string }> {
    return request<{ message: string }>(
      "/auth/logout",
      { method: "POST" },
      accessToken,
    );
  },

  getMe(accessToken: string): Promise<User> {
    return request<User>("/auth/me", {}, accessToken);
  },

  listProfiles(accessToken: string): Promise<FinancialProfile[]> {
    return request<FinancialProfile[]>("/profiles", {}, accessToken);
  },
};
