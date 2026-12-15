local s_CSM_UIC_Skills_StaminaBar = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_UIC_Skills_StaminaBar:OnConstruct(waitingList)
  self.bShowStaminaBar = false
  self.StaminaProgress = 1
  self.TimeOfHideStaminaBar = 1
  self.Timer_HideStaminaBar = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_HideStaminaBar:Bind(self, self.TryCloseStaminaBar)
  self.StaminaInfo = {
    PrevStaminaProgress = 0,
    StaminaProgress = 0,
    bAddStamina = false,
    bConsumeStamina = false
  }
end

function s_CSM_UIC_Skills_StaminaBar:OnInitialize(waitingList)
  self.StaminaBar_Lua = self.ViewModel:GetWidgetLuaObject("UMG_Skills_StaminaBar")
  self.ProxyHandle = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.HUD_BattleStaminaBar,
    WidgetName = "UMG_Skills_StaminaBar"
  })
  self.CharacterInfoFacade = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self.RoleManagerModule = self:GetOtherSubModule("RoleManager")
end

function s_CSM_UIC_Skills_StaminaBar:OnUnInitialize()
  if self.OnFastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnFastCoreTickHandle)
    self.OnFastCoreTickHandle = nil
  end
end

function s_CSM_UIC_Skills_StaminaBar:OnActive()
end

function s_CSM_UIC_Skills_StaminaBar:OnClear(waitingList)
end

function s_CSM_UIC_Skills_StaminaBar:OnSystemFunctionActive()
  self.PlayerController = UE.UGameplayStatics.GetPlayerController(_SP.GetWorld(), 0)
  self.ProxyHandle:OnSystemFunctionActiveFinish()
  self:StartCheckBattleStamina()
end

function s_CSM_UIC_Skills_StaminaBar:OnSystemFunctionDeActive()
  self.ViewModel:CloseWidget("UMG_Skills_StaminaBar")
  self.ProxyHandle:OnSystemFunctionDeActiveFinish()
  self:StopCheckBattleStamina()
end

function s_CSM_UIC_Skills_StaminaBar:StartCheckBattleStamina()
  self.OnFastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
end

function s_CSM_UIC_Skills_StaminaBar:StopCheckBattleStamina()
  if self.OnFastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnFastCoreTickHandle)
    self.OnFastCoreTickHandle = nil
  end
  self.bShowStaminaBar = false
  self.StaminaProgress = 1
  self.Timer_HideStaminaBar:Reset()
  if self.StaminaBar_Lua then
    self.StaminaBar_Lua:ResetData()
  end
end

function s_CSM_UIC_Skills_StaminaBar:OnFastCoreTick(DeltaTime)
  if self.CharacterInfoFacade then
    self:UpdateData()
    self:UpdateStaminaBarPos()
    if self.bShowStaminaBar and self.StaminaBar_Lua then
      self.StaminaBar_Lua:OnFastCoreTick(DeltaTime)
      self:CheckShouldHideStaminaBar()
      self.Timer_HideStaminaBar:TickEvent(DeltaTime)
    end
  end
end

function s_CSM_UIC_Skills_StaminaBar:UpdateData()
  local Ret, CurStamina, MaxStamina, bAddStamina, bConsumeStamina = self.CharacterInfoFacade:GetTeamResourcesStamina()
  if not Ret then
    return
  end
  local StaminaProgress = CurStamina / MaxStamina
  if self.StaminaProgress ~= StaminaProgress and not self.bShowStaminaBar then
    self.StaminaInfo.PrevStaminaProgress = self.StaminaProgress
    self.StaminaInfo.StaminaProgress = StaminaProgress
    self.StaminaInfo.bAddStamina = bAddStamina
    self.StaminaInfo.bConsumeStamina = bConsumeStamina
    self:TryOpenStaminaBar()
  elseif self.bShowStaminaBar then
    self.StaminaInfo.PrevStaminaProgress = self.StaminaProgress
    self.StaminaInfo.StaminaProgress = StaminaProgress
    self.StaminaInfo.bAddStamina = bAddStamina
    self.StaminaInfo.bConsumeStamina = bConsumeStamina
    if bConsumeStamina then
      self.Timer_HideStaminaBar:Reset()
    end
  end
  self.StaminaProgress = StaminaProgress
end

function s_CSM_UIC_Skills_StaminaBar:CheckShouldHideStaminaBar()
  if not self.bShowStaminaBar then
    return
  end
  if self.StaminaInfo.StaminaProgress >= 1 and self.StaminaInfo.PrevStaminaProgress < self.StaminaInfo.StaminaProgress and not self.Timer_HideStaminaBar:IsStart() then
    self.Timer_HideStaminaBar:Reset()
    self.Timer_HideStaminaBar:Start(false, self.TimeOfHideStaminaBar)
    _SP.Logger.Log("s_CSM_UIC_Skills_StaminaBar:CheckShouldHideStaminaBar TryCloseStaminaBar")
  end
end

function s_CSM_UIC_Skills_StaminaBar:GetStaminaInfo()
  return self.StaminaInfo
end

local WorldLocation = UE.FVector(0, 0, 0)
local ScreenPosition = UE.FVector2D(0, 0)

function s_CSM_UIC_Skills_StaminaBar:UpdateStaminaBarPos()
  if not self.RoleManagerModule or not self.PlayerController then
    return
  end
  local X, Y, Z, Offset = self.RoleManagerModule:GetSocketLocationAndOffset()
  WorldLocation.X = X
  WorldLocation.Y = Y
  WorldLocation.Z = Z
  if 0 == X and 0 == Y and 0 == Z then
    local player = UE.UGameplayStatics.GetPlayerCharacter(_SP.GetWorld(), 0)
    if player then
      local location = player:K2_GetActorLocation()
      WorldLocation.X = location.X
      WorldLocation.Y = location.Y
      WorldLocation.Z = location.Z
    end
  end
  local bRet = UE.UGameplayStatics.ProjectWorldToScreen(self.PlayerController, WorldLocation, ScreenPosition, false)
  if not bRet then
    return
  end
  if self.StaminaBar_Lua then
    self.StaminaBar_Lua:UpdateStaminaBarPos(ScreenPosition)
  end
end

function s_CSM_UIC_Skills_StaminaBar:TryOpenStaminaBar()
  if not self.bShowStaminaBar then
    self.Timer_HideStaminaBar:Reset()
    self.bShowStaminaBar = true
    self.ViewModel:OpenWidget("UMG_Skills_StaminaBar")
  end
end

function s_CSM_UIC_Skills_StaminaBar:TryCloseStaminaBar()
  if self.bShowStaminaBar then
    self.bShowStaminaBar = false
    self.ViewModel:CloseWidget("UMG_Skills_StaminaBar")
  end
end

return s_CSM_UIC_Skills_StaminaBar
