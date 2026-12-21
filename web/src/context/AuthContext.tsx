"use client";

import React, {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
} from "react";

import {
  ApiError,
  apiClient,
  clearStoredTokens,
  getStoredActiveProfileType,
  getStoredTokens,
  setStoredActiveProfileType,
  storeTokens,
} from "@/lib/api";
import type {
  FinancialProfile,
  LoginPayload,
  ProfileType,
  RegisterPayload,
  User,
} from "@/types/api";

interface AuthContextValue {
  user: User | null;
  accessToken: string | null;
  loading: boolean;
  activeProfileType: ProfileType;
  activeProfile: FinancialProfile | null;
  personalProfile: FinancialProfile | null;
  businessProfile: FinancialProfile | null;
  setActiveProfileType: (profileType: ProfileType) => void;
  login: (payload: LoginPayload) => Promise<void>;
  register: (payload: RegisterPayload) => Promise<void>;
  logout: () => Promise<void>;
  refreshUser: () => Promise<void>;
}

const AuthContext = createContext<AuthContextValue | undefined>(undefined);

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [user, setUser] = useState<User | null>(null);
  const [accessToken, setAccessToken] = useState<string | null>(null);
  const [loading, setLoading] = useState<boolean>(true);
  const [activeProfileType, setActiveProfileTypeState] = useState<ProfileType>("personal");

  const setActiveProfileType = useCallback((profileType: ProfileType) => {
    setActiveProfileTypeState(profileType);
    setStoredActiveProfileType(profileType);
  }, []);

  const hydrateSession = useCallback(async () => {
    setLoading(true);
    setActiveProfileTypeState(getStoredActiveProfileType());
    const { accessToken: storedAccess, refreshToken: storedRefresh } = getStoredTokens();

    if (!storedAccess && !storedRefresh) {
      setUser(null);
      setAccessToken(null);
      setLoading(false);
      return;
    }

    try {
      if (storedAccess) {
        const me = await apiClient.getMe(storedAccess);
        setUser(me);
        setAccessToken(storedAccess);
        setLoading(false);
        return;
      }
    } catch (err) {
      if (!(err instanceof ApiError) || err.status !== 401 || !storedRefresh) {
        clearStoredTokens();
        setUser(null);
        setAccessToken(null);
        setLoading(false);
        return;
      }
    }

    if (storedRefresh) {
      try {
        const refreshed = await apiClient.refresh(storedRefresh);
        storeTokens(refreshed);
        const me = await apiClient.getMe(refreshed.access_token);
        setUser(me);
        setAccessToken(refreshed.access_token);
      } catch {
        clearStoredTokens();
        setUser(null);
        setAccessToken(null);
      }
    }
    setLoading(false);
  }, []);

  useEffect(() => {
    void hydrateSession();
  }, [hydrateSession]);

  const login = useCallback(async (payload: LoginPayload) => {
    const res = await apiClient.login(payload);
    storeTokens(res.tokens);
    setAccessToken(res.tokens.access_token);
    setUser(res.user);
  }, []);

  const register = useCallback(async (payload: RegisterPayload) => {
    const res = await apiClient.register(payload);
    storeTokens(res.tokens);
    setAccessToken(res.tokens.access_token);
    setUser(res.user);
    setActiveProfileType("personal");
  }, [setActiveProfileType]);

  const logout = useCallback(async () => {
    const token = accessToken ?? getStoredTokens().accessToken;
    if (token) {
      try {
        await apiClient.logout(token);
      } catch {
        // Proceed with local token cleanup even if server session already expired
      }
    }
    clearStoredTokens();
    setUser(null);
    setAccessToken(null);
  }, [accessToken]);

  const refreshUser = useCallback(async () => {
    const token = accessToken ?? getStoredTokens().accessToken;
    if (!token) return;
    const me = await apiClient.getMe(token);
    setUser(me);
  }, [accessToken]);

  const personalProfile = useMemo(
    () => user?.profiles.find((p) => p.profile_type === "personal") ?? null,
    [user],
  );

  const businessProfile = useMemo(
    () => user?.profiles.find((p) => p.profile_type === "business") ?? null,
    [user],
  );

  const activeProfile = useMemo(
    () =>
      (activeProfileType === "business" ? businessProfile : personalProfile) ??
      personalProfile ??
      businessProfile ??
      null,
    [activeProfileType, personalProfile, businessProfile],
  );

  const value = useMemo<AuthContextValue>(
    () => ({
      user,
      accessToken,
      loading,
      activeProfileType,
      activeProfile,
      personalProfile,
      businessProfile,
      setActiveProfileType,
      login,
      register,
      logout,
      refreshUser,
    }),
    [
      user,
      accessToken,
      loading,
      activeProfileType,
      activeProfile,
      personalProfile,
      businessProfile,
      setActiveProfileType,
      login,
      register,
      logout,
      refreshUser,
    ],
  );

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>;
}

export function useAuth(): AuthContextValue {
  const ctx = useContext(AuthContext);
  if (!ctx) {
    throw new Error("useAuth must be used inside AuthProvider.");
  }
  return ctx;
}
