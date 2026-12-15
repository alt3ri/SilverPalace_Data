local s_BW_NPCEB_NativeBridgeSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_NPCEB_NativeBridgeSystem:OnConstruct(WaitingList)
  self.EnterExitBattleSystem = _SP.GetSPGameSystem(UE.USPEnterExitBattleSystem.StaticClass())
  if not self.EnterExitBattleSystem then
    _SP.Logger.LogError("[NPCEB-NativeBridge] SPEnterExitBattleSystem is unavailable")
    return
  end
  local enterExitBattleConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_EnterExitBattleConfig, 1)
  if enterExitBattleConfig and enterExitBattleConfig.ConfigPath then
    if self.EnterExitBattleSystem:RequestLoadConfig(enterExitBattleConfig.ConfigPath) then
      _SP.Logger.Log("s_BW_NPCEB_NativeBridgeSystem:OnConstruct Load EnterExitBattle Config Succeed")
    else
      _SP.Logger.LogCfgError("C_EnterExitBattleConfig", 1, nil, "enterExitBattleConfig:OnConstruct Load EnterExitBattle Config Failed")
      return
    end
  end
  self.EnterExitBattleSystem:OnConfigLoaded()
  self.OnEnterBattleRoleCompletedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnExitBattleRoleCompletedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_BW_NPCEB_NativeBridgeSystem:OnInitialize(WaitingList)
  self.EnterExitBattleSystem:LuaInitializeSystem()
  self.EnterCompletedHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnEnterBattleRoleCompleted, self, self.OnEnterBattleRoleCompleted)
  self.ExitCompletedHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnExitBattleRoleCompleted, self, self.OnExitBattleRoleCompleted)
end

function s_BW_NPCEB_NativeBridgeSystem:OnActive(WaitingList)
  if self.EnterExitBattleSystem then
    self.EnterExitBattleSystem:LuaActiveSystem()
  end
end

function s_BW_NPCEB_NativeBridgeSystem:OnUnInitialize()
  if self.EnterCompletedHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.EnterCompletedHandle)
    self.EnterCompletedHandle = nil
  end
  if self.ExitCompletedHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.ExitCompletedHandle)
    self.ExitCompletedHandle = nil
  end
  if self.EnterExitBattleSystem then
    self.EnterExitBattleSystem:LuaDeactivateSystem()
  end
  if self.EnterExitBattleSystem then
    self.EnterExitBattleSystem:LuaUninitializeSystem()
  end
  self.EnterExitBattleSystem = nil
end

function s_BW_NPCEB_NativeBridgeSystem:_UseHilbertBattle()
  return _SP.ModuleManager.CurrentModuleType == _SP.CommonDefine.ModuleType.WantedPoster
end

function s_BW_NPCEB_NativeBridgeSystem:_CallNative(methodName, ...)
  local nativeSystem = self.EnterExitBattleSystem
  local method = nativeSystem and nativeSystem[methodName]
  if type(method) ~= "function" then
    _SP.Logger.LogWarn("[NPCEB-NativeBridge] native method is unavailable: %s", methodName)
    return false
  end
  return method(nativeSystem, ...)
end

function s_BW_NPCEB_NativeBridgeSystem:NormalEnterBattle()
  return self:_CallNative("NormalEnterBattle", self:_UseHilbertBattle())
end

function s_BW_NPCEB_NativeBridgeSystem:ForceEnterBattle()
  return self:_CallNative("ForceEnterBattle", self:_UseHilbertBattle())
end

function s_BW_NPCEB_NativeBridgeSystem:ExposeEnterBattle(gameEffectID, warpLocation)
  return self:_CallNative("ExposeEnterBattle", gameEffectID or 0, warpLocation or UE.FVector(0, 0, 0), self:_UseHilbertBattle())
end

function s_BW_NPCEB_NativeBridgeSystem:SpecialExposeEnterBattle(gameEffectID, warpLocation)
  return self:_CallNative("SpecialExposeEnterBattle", gameEffectID or 0, warpLocation or UE.FVector(0, 0, 0), self:_UseHilbertBattle())
end

function s_BW_NPCEB_NativeBridgeSystem:SpecialEnterBattle()
  return self:_CallNative("SpecialEnterBattle")
end

function s_BW_NPCEB_NativeBridgeSystem:EnterBattleOnHorse()
  return self:_CallNative("EnterBattleOnHorse", self:_UseHilbertBattle())
end

function s_BW_NPCEB_NativeBridgeSystem:NormalExitBattle()
  return self:_CallNative("NormalExitBattle")
end

function s_BW_NPCEB_NativeBridgeSystem:SpecialExitBattle()
  return self:_CallNative("SpecialExitBattle")
end

function s_BW_NPCEB_NativeBridgeSystem:ForceExitBattle()
  return self:_CallNative("ForceExitBattle")
end

function s_BW_NPCEB_NativeBridgeSystem:TryExitBattle(battleType)
  return self:_CallNative("TryExitBattle", battleType)
end

function s_BW_NPCEB_NativeBridgeSystem:IsEnteringBattle()
  local nativeSystem = self.EnterExitBattleSystem
  if not nativeSystem or type(nativeSystem.IsEnteringBattle) ~= "function" then
    _SP.Logger.LogWarn("[NPCEB-NativeBridge] native enter status is unavailable")
    return nil
  end
  return self:_CallNative("IsEnteringBattle")
end

function s_BW_NPCEB_NativeBridgeSystem:SetExitBattleReason(Reason)
  return self:_CallNative("SetExitBattleReason", Reason)
end

function s_BW_NPCEB_NativeBridgeSystem:GetExitBattleReason()
  return self:_CallNative("GetExitBattleReason")
end

function s_BW_NPCEB_NativeBridgeSystem:CanEnterBattle()
  return self:_CallNative("CanEnterBattle")
end

function s_BW_NPCEB_NativeBridgeSystem:IsRoleTransitioning()
  return self:_CallNative("IsRoleTransitioning")
end

function s_BW_NPCEB_NativeBridgeSystem:IsRoleCancelable()
  return self:_CallNative("IsRoleCancelable")
end

function s_BW_NPCEB_NativeBridgeSystem:RequestExposeEnterBattleParam(attackType, npcInstanceID, exposeReactionType, exposeSubReactionType)
  return self:_CallNative("RequestExposeEnterBattleParam", attackType, npcInstanceID, exposeReactionType, exposeSubReactionType)
end

function s_BW_NPCEB_NativeBridgeSystem:PreloadGameEffects(gameEffectIDs)
  local effectIDArray = UE.TArray(0)
  for _, effectID in pairs(gameEffectIDs) do
    effectIDArray:Add(effectID)
  end
  local handles = self:_CallNative("PreloadGameEffects", effectIDArray)
  return handles and _SP.TypeConversion.toLuaTArray(handles) or nil
end

function s_BW_NPCEB_NativeBridgeSystem:UnloadGameEffects(handles)
  local handleArray = UE.TArray(0)
  for _, handle in pairs(handles) do
    handleArray:Add(handle)
  end
  self:_CallNative("UnloadGameEffects", handleArray)
end

function s_BW_NPCEB_NativeBridgeSystem:OnEnterBattleRoleCompleted()
  self.OnEnterBattleRoleCompletedDelegate:Broadcast()
end

function s_BW_NPCEB_NativeBridgeSystem:OnExitBattleRoleCompleted()
  self.OnExitBattleRoleCompletedDelegate:Broadcast()
end

function s_BW_NPCEB_NativeBridgeSystem:InitializeExposeEnterBattleConfig()
  return self:_CallNative("InitializeExposeEnterBattleConfig")
end

function s_BW_NPCEB_NativeBridgeSystem:PlayerPreExitBattleGE(bSpecialExitBattle)
  return self:_CallNative("PlayerPreExitBattleGE", bSpecialExitBattle)
end

function s_BW_NPCEB_NativeBridgeSystem:StartBattleBegin()
  return self:_CallNative("StartBattleBegin")
end

return s_BW_NPCEB_NativeBridgeSystem
