local c_UMG_Ashley_Boss_HealthWidget_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local EBossLockState = {
  Default = 0,
  None = 1,
  Lock = 2,
  Execute = 3
}

function c_UMG_Ashley_Boss_HealthWidget_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    BossName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HealthPercent = _SP.CommonDefine.WidgetLuaBindingType.float,
    HealthPercentDelay = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPRich_Damage_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Slider_Delay_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pro_Hit_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pro_Hit_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pro_Normal_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pro_Normal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slider_Delay_1_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slider_Delay_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pro_Dizziness_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_HealthLock_Delay_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_HealthLock_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pro_LockDelay_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pro_Lock_Percent = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self.BuffUITableData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BuffUITable) or {}
  self.BuffColorMap = {
    [1] = "B2F47F",
    [2] = "B3443C",
    [3] = "FFE089",
    [4] = "61EAFF"
  }
  self.WeakCurve = self.ParentSubModule:GetSubModuleSystem("BossHealth").WeakCurve
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.BattleFieldModule = self.ParentSubModule:GetOtherSubModule("BattleFieldModule")
  local AshleyBossWarModule = self.ParentSubModule:GetOtherSubModule("AshleyBossWarModule")
  if AshleyBossWarModule then
    self.ElementStateSystem = AshleyBossWarModule:GetSubModuleSystem("ElementState")
    self.ExecuteSystem = AshleyBossWarModule:GetSubModuleSystem("Execute")
  end
  self.CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self.BuffEntryBindList = {}
  self.BuffEntryBindList[#self.BuffEntryBindList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_Buff.BP_OnItemRemoveEnd, self, self.OnRemoveBuffListEntry)
  self.BuffEntryBindList[#self.BuffEntryBindList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_Element.BP_OnItemRemoveEnd, self, self.OnRemoveElementListEntry)
  self.OnFastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
  self.HPDecreaseTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.HPDecreaseTimer:Bind(self, self.UpdateDelayHealthPercent)
  self.StunAddChangeTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.StunAddChangeTimer:Bind(self, self.UpdateStunPercentDelay)
  self.UIControllerSubModule = self:GetOtherSubModule("CommonUISubModule")
  if self.UIControllerSubModule then
    self.Bind_OnMainUIActive = self.UIControllerSubModule.Delegate_OnMainUIActive:Register(self, self.ShowBossWidget)
    self.Bind_OnMainUIDeActive = self.UIControllerSubModule.Delegate_OnMainUIDeActive:Register(self, self.HideBossWidget)
  end
  self.BuffIconHandle = {}
  self.BuffIcon = {}
  self:InitValue()
  self.TweenTool = self:GetOtherSubModule("TweenTool")
  if self.TweenTool then
    self.TweenToolRegisterID = self.TweenTool:RegisterTweenTool(self)
  end
  self.CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
end

function c_UMG_Ashley_Boss_HealthWidget_V2:InitValue()
  self.CurHealthPercent = 1
  self.IsHealthVibratePlaying = false
  self.IsStuning = false
  self.CurStunPercent = 0
  self.IsWeaking = false
  self.WeekPercent = 0
  self.IsPlayingWeakDark = false
  self.LastDamageMultipleValue = 0
  self.bPursueDamageActive = nil
  self:ResetBuffData()
  self:ResetElementData()
  self.WidgetBP.List_Buff:ClearItems()
  self.WidgetBP.List_Element:ClearItems()
  self.LockState = EBossLockState.Default
  self.IsHUDActive = true
  self.CurMonsterInfoID = -1
  self.CurWeakMaxAttackedCount = -1
  self.IsDoExecute = false
  self.CanExecute = false
  self.IsLockMonster = false
end

function c_UMG_Ashley_Boss_HealthWidget_V2:InitShowWidget()
  self.WidgetBP:SetRenderOpacity(1)
  self:SycnHealthBar()
  self:SycnCurStunBar()
  self:SetDamageMultipleInfo(1, false)
  self:SetWidgetLuaBindingValue("Pro_Dizziness_Percent", 0)
  self:UpdateBossName()
  self:StartStunHighLight()
  self:StopStunHighLight(nil, false)
  self:SetCanNotStun(false, true)
  self:SetHPLock(false, 1, true)
  self:SetStunLock(false, 0, true)
end

function c_UMG_Ashley_Boss_HealthWidget_V2:OnUnInitialize()
  if self.OnFastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnFastCoreTickHandle)
    self.OnFastCoreTickHandle = nil
  end
  if self.HPDecreaseTimer then
    self.HPDecreaseTimer:UnBind()
    self.HPDecreaseTimer = nil
  end
  if self.StunAddChangeTimer then
    self.StunAddChangeTimer:UnBind()
    self.StunAddChangeTimer = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for _, v in pairs(self.BuffEntryBindList) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  self.BuffEntryBindList = {}
  if self.UIControllerSubModule then
    if self.Bind_OnMainUIActive then
      self.UIControllerSubModule.Delegate_OnMainUIActive:UnRegister(self.Bind_OnMainUIActive)
    end
    if self.Bind_OnMainUIDeActive then
      self.UIControllerSubModule.Delegate_OnMainUIDeActive:UnRegister(self.Bind_OnMainUIDeActive)
    end
  end
  for _, v in pairs(self.BuffIconHandle) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(v)
  end
  self.BuffIconHandle = {}
  self.BuffIcon = {}
  self:ReleaseUILoaderHandle()
  if self.TweenTool then
    self.TweenTool:UnregisterTweenTool(self.TweenToolRegisterID)
    self.TweenTool = nil
  end
  _SP.Logger.Log("c_UMG_Ashley_Boss_HealthWidget_V2 OnUnInitialize")
end

function c_UMG_Ashley_Boss_HealthWidget_V2:OnShow()
  if self.BattleFieldModule then
    self.battlefield_ashleyboss = self.BattleFieldModule:GetCurrentBattleField()
  end
  if not self.IsHUDActive then
    self.WidgetBP:StopAnimation("Common_In")
    self.WidgetBP:PlayAnimation("Show_Out")
    _SP.Logger.Log("c_UMG_Ashley_Boss_HealthWidget_V2 OnShow Show_Out")
  end
  self.WidgetBP:SetRenderOpacity(1)
  if self.battlefield_ashleyboss then
    self.battlefield_ashleyboss.OnUINameIDChange:Bind(self, self.UpdateBossName)
    self.battlefield_ashleyboss.OnHealthChange:Bind(self, self.UpdateHealthBar)
    self.battlefield_ashleyboss.OnStunPercentChange:Bind(self, self.UpdateStunBar)
    local StaggerTriggerCount = self.battlefield_ashleyboss:GetStaggerTriggerCount() or 0
    if self.CurStaggerTriggerCount ~= StaggerTriggerCount then
      self:SetStaggerTriggerFlag(StaggerTriggerCount)
      self.CurStaggerTriggerCount = StaggerTriggerCount
    end
  end
  if self.ElementStateSystem then
    self.ElementStateSystem.OnElementStateUpdate:Bind(self, self.UpdateElementStateOptimize)
  end
  if self.ExecuteSystem then
    self.ExecuteStateUpdateRegisterId = self.ExecuteSystem.OnExecuteStateUpdate:Register(self, self.ExecuteStateUpdate)
  end
  self.AshleyBossHealthWidgetSystem = self.ParentSubModule:GetSubModuleSystem("AshleyBossHealthWidgetSystem")
  if self.AshleyBossHealthWidgetSystem then
    self.AshleyBossHealthWidgetSystem.AshleyBossBattlefield_OnStunTimePercentChange:Bind(self, self.SetStunDecrease)
  end
  self:TryAddBossHealthDecorator()
  self:InitShowWidget()
end

function c_UMG_Ashley_Boss_HealthWidget_V2:OnHidden()
  _SP.Logger.Log("c_UMG_Ashley_Boss_HealthWidget_V2 OnHidden , HP:" .. self.CurHealthPercent)
  if self.battlefield_ashleyboss ~= nil then
    self.battlefield_ashleyboss.OnHealthChange:UnBind()
    self.battlefield_ashleyboss.OnStunPercentChange:UnBind()
    self.battlefield_ashleyboss.OnUINameIDChange:UnBind()
    self.battlefield_ashleyboss = nil
  end
  if nil ~= self.ExecuteSystem and self.ExecuteStateUpdateRegisterId then
    self.ExecuteSystem.OnExecuteStateUpdate:UnRegister(self.ExecuteStateUpdateRegisterId)
    self.ExecuteStateUpdateRegisterId = nil
  end
  if nil ~= self.ElementStateSystem then
    self.ElementStateSystem.OnElementStateUpdate:UnBind()
  end
  if self.AshleyBossHealthWidgetSystem then
    self.AshleyBossHealthWidgetSystem.AshleyBossBattlefield_OnStunTimePercentChange:UnBind()
  end
  if self.TweenTool and self.TweenToolRegisterID then
    if self.HealthDelayChangeID then
      self.TweenTool:StopTweenNumberValueChange(self.TweenToolRegisterID, self.HealthDelayChangeID)
    end
    if self.StunDelayChangeID then
      self.TweenTool:StopTweenNumberValueChange(self.TweenToolRegisterID, self.StunDelayChangeID)
    end
  end
  self:InitValue()
end

function c_UMG_Ashley_Boss_HealthWidget_V2:HideBossWidget()
  if self.IsHUDActive and self.bIsShow then
    self.IsHUDActive = false
    self.WidgetBP:StopAnimation("Common_In")
    self.WidgetBP:PlayAnimation("Show_Out")
    _SP.Logger.Log("c_UMG_Ashley_Boss_HealthWidget_V2 HideBossWidget")
  end
end

function c_UMG_Ashley_Boss_HealthWidget_V2:ShowBossWidget()
  if self.bIsShow and not self.IsHUDActive then
    self.IsHUDActive = true
    self.WidgetBP:PlayAnimation("Show_In")
    _SP.Logger.Log("c_UMG_Ashley_Boss_HealthWidget_V2 ShowBossWidget")
  end
end

function c_UMG_Ashley_Boss_HealthWidget_V2:OnFastCoreTick(DeltaTime)
  if self.battlefield_ashleyboss == nil then
    return
  end
  local BattleFieldSystem = self.battlefield_ashleyboss.BattleFieldSystem
  if nil == BattleFieldSystem then
    return
  end
  local UEBattleFieldSystem = BattleFieldSystem.UEBattleFieldSystem
  if nil == UEBattleFieldSystem then
    return
  end
  local BattleField = UEBattleFieldSystem.GetCurrentBattleField and UEBattleFieldSystem:GetCurrentBattleField()
  if nil == BattleField then
    return
  end
  if self.HPDecreaseTimer then
    self.HPDecreaseTimer:TickEvent(DeltaTime)
  end
  if self.StunAddChangeTimer then
    self.StunAddChangeTimer:TickEvent(DeltaTime)
  end
  self:UpdateBossNameLock()
  if self.battlefield_ashleyboss.GetBuffDisplayList then
    self:UpdateBuffDataOptimize(self.battlefield_ashleyboss:GetBuffDisplayList())
  end
end

function c_UMG_Ashley_Boss_HealthWidget_V2:ExecuteStateUpdate(ExecuteState)
  if ExecuteState == self.ExecuteSystem.ExecuteState.CAN_EXECUTE then
    self.CanExecute = true
  elseif ExecuteState == self.ExecuteSystem.ExecuteState.STUN and self.CanExecute then
    self.CanExecute = false
    self.IsDoExecute = true
  elseif ExecuteState == self.ExecuteSystem.ExecuteState.NORMAL then
    if self.CanExecute then
      self.IsDoExecute = true
    end
    self.CanExecute = false
  end
end

function c_UMG_Ashley_Boss_HealthWidget_V2:UpdateBossName()
  if self.battlefield_ashleyboss then
    self:SetWidgetLuaBindingLocalizedText("BossName", self.battlefield_ashleyboss:GetUIName())
  end
end

function c_UMG_Ashley_Boss_HealthWidget_V2:UpdateBossNameLock()
  local boss = self.battlefield_ashleyboss
  if not boss then
    return
  end
  local newState = EBossLockState.None
  if boss.CanBeExecuted and boss:CanBeExecuted() then
    newState = EBossLockState.Execute
  elseif boss.IsHardLockTarget and boss:IsHardLockTarget() then
    newState = EBossLockState.Lock
  end
  local oldState = self.LockState
  if oldState == newState then
    return
  end
  if newState == EBossLockState.None and self.IsLockMonster then
    self.IsLockMonster = false
    self.WidgetBP:PlayAnimation("Lock_Out")
  elseif oldState == EBossLockState.None and newState == EBossLockState.Lock then
    self.IsLockMonster = true
    self.WidgetBP:PlayAnimation("Lock_In")
  elseif oldState == EBossLockState.Lock and newState == EBossLockState.Execute then
    self.WidgetBP:PlayAnimation("Lock_Execute")
  elseif oldState == EBossLockState.Execute and newState == EBossLockState.Lock then
    self.WidgetBP:PlayAnimation("Lock_Execute_Out")
  end
  self.LockState = newState
end

function c_UMG_Ashley_Boss_HealthWidget_V2:UpdateHealthBar()
  if not self.battlefield_ashleyboss then
    return
  end
  local HP_Percent = self.battlefield_ashleyboss:GetHealthPercent()
  local IsLockHP = self.battlefield_ashleyboss:IsHPLocked()
  self:SetHPLock(IsLockHP, self.CurHealthPercent)
  if HP_Percent ~= self.CurHealthPercent then
    self.WidgetBP:PlayAnimation("Health_Hit")
    if self.IsHealthVibratePlaying == false then
      self.IsHealthVibratePlaying = true
      self.WidgetBP:PlayAnimation("Health_Vibrate")
    end
    self:SetWidgetLuaBindingValue("HealthPercent", HP_Percent)
    self:SetWidgetLuaBindingValue("Slider_Delay_Value", HP_Percent)
    self.CurHealthPercent = HP_Percent
    self.HPDecreaseTimer:Reset()
    if 0 ~= HP_Percent then
      self.HPDecreaseTimer:Start(false, self.WidgetBP.DelayTime)
    else
      self:UpdateDelayHealthPercent()
    end
  end
end

function c_UMG_Ashley_Boss_HealthWidget_V2:Health_Vibrate_OnAnimationEnd()
  self.IsHealthVibratePlaying = false
end

function c_UMG_Ashley_Boss_HealthWidget_V2:SetHPLock(IsLockHP, HP_Percent, IsReset)
  if not self.LastHPLock and IsLockHP then
    self:SetWidgetLuaBindingValue("ProgressBar_HealthLock_Percent", HP_Percent)
    self.WidgetBP:StopAnimation("LockHP_Out")
    self.WidgetBP:StopAnimation("LockHP_In")
    self.WidgetBP:PlayAnimation("LockHP_In")
  elseif IsReset then
    local EndTime = self.WidgetBP.LockHP_Out:GetEndTime()
    self.WidgetBP:PlayAnimation("LockHP_Out", EndTime - 0.001, 1)
  elseif self.LastHPLock and not IsLockHP then
    self.WidgetBP:StopAnimation("LockHP_In")
    self.WidgetBP:StopAnimation("LockHP_Out")
    self.WidgetBP:PlayAnimation("LockHP_Out")
    self.LastHPLock = IsLockHP
  end
  self.LastHPLock = IsLockHP
end

function c_UMG_Ashley_Boss_HealthWidget_V2:UpdateDelayHealthPercent()
  if self.TweenTool and self.TweenToolRegisterID then
    if self.HealthDelayChangeID then
      self.TweenTool:StopTweenNumberValueChange(self.TweenToolRegisterID, self.HealthDelayChangeID)
    end
    local StartPercent = self.WidgetBinding.HealthPercentDelay or 1
    self.HealthDelayChangeID = self.TweenTool:TweenNumberValueChange(self.TweenToolRegisterID, StartPercent, self.CurHealthPercent, self.WidgetBP.DelayUpdateTime, 0, self.OnHealthLerpUpdate, self.OnHealthLerpFinish)
  end
end

function c_UMG_Ashley_Boss_HealthWidget_V2:OnHealthLerpUpdate(Value)
  self:SetWidgetLuaBindingValue("HealthPercentDelay", Value)
end

function c_UMG_Ashley_Boss_HealthWidget_V2:OnHealthLerpFinish(Value)
  self:SetWidgetLuaBindingValue("HealthPercentDelay", Value)
end

function c_UMG_Ashley_Boss_HealthWidget_V2:SycnHealthBar(HealthPercent)
  if nil ~= HealthPercent then
    self.CurHealthPercent = HealthPercent
  end
  self:SetWidgetLuaBindingValue("HealthPercent", self.CurHealthPercent)
  self:SetWidgetLuaBindingValue("Slider_Delay_Value", self.CurHealthPercent)
  self:SetWidgetLuaBindingValue("HealthPercentDelay", self.CurHealthPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_HealthLock_Percent", self.CurHealthPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_HealthLock_Delay_Percent", 0)
end

function c_UMG_Ashley_Boss_HealthWidget_V2:UpdateStunBar()
  if self.battlefield_ashleyboss == nil then
    return
  end
  local IsNormalWeak = false
  local IsRecoveringWeak = false
  if self.battlefield_ashleyboss.IsRecoveringWeak then
    IsRecoveringWeak = self.battlefield_ashleyboss:IsRecoveringWeak()
  end
  if self.battlefield_ashleyboss.IsNormalWeak then
    IsNormalWeak = self.battlefield_ashleyboss:IsNormalWeak()
  end
  local IsWeaking = IsRecoveringWeak or IsNormalWeak
  local IsStuning = self.battlefield_ashleyboss:IsStun()
  local WeakMaxAttackedCount = self.battlefield_ashleyboss:GetWeakMaxAttackedCount()
  local PursueDamageRate = self.CharacterInfo and self.CharacterInfo:GetAshleyBossBeAttackedRate()
  local bPursueDamageActive = self.battlefield_ashleyboss:IsPursueDamageActive()
  local StunPercent = self.battlefield_ashleyboss:GetStunPercent()
  local bCanNotStun = self.battlefield_ashleyboss:CanNotStun() and not IsWeaking and not IsStuning
  local bLockStunValue = self.battlefield_ashleyboss:IsStunValueLocked() and not IsWeaking and not IsStuning
  self:SetStunLock(bLockStunValue, IsWeaking and 1 or StunPercent)
  self:SetCanNotStun(bCanNotStun)
  if PursueDamageRate ~= self.LastDamageMultipleValue or bPursueDamageActive ~= self.bPursueDamageActive then
    self:SetDamageMultipleInfo(PursueDamageRate, bPursueDamageActive)
  end
  if not self.IsWeaking and IsWeaking then
    _SP.Logger.Log("c_UMG_Ashley_Boss_HealthWidget_V2 UpdateStunBar StartWeak: self.IsWeaking :" .. tostring(self.IsWeaking) .. " IsRecoveringWeak:" .. tostring(IsWeaking))
    self:StartWeak()
  elseif self.IsWeaking and not IsWeaking then
    _SP.Logger.Log("c_UMG_Ashley_Boss_HealthWidget_V2 UpdateStunBar EndWeak: self.IsWeaking :" .. tostring(self.IsWeaking) .. " IsRecoveringWeak:" .. tostring(IsWeaking))
    self:EndWeak()
  end
  if not self.IsStuning and IsStuning then
    _SP.Logger.Log("c_UMG_Ashley_Boss_HealthWidget_V2 UpdateStunBar StartStunHighLight: IsStun:" .. tostring(IsStuning) .. " self.IsStuning:" .. tostring(self.IsStuning))
    self:StartStunHighLight()
  elseif self.IsStuning and not IsStuning then
    _SP.Logger.Log("c_UMG_Ashley_Boss_HealthWidget_V2 UpdateStunBar StopStunHighLight: IsStun:" .. tostring(IsStuning) .. " self.IsStuning:" .. tostring(self.IsStuning))
    self:StopStunHighLight(nil, self.IsDoExecute)
  end
  self:SetStunPercent(StunPercent)
  self:UpdateWeakChange(StunPercent, WeakMaxAttackedCount)
end

function c_UMG_Ashley_Boss_HealthWidget_V2:SetStaggerTriggerFlag(StaggerTriggerCount)
  local Slot = self.WidgetBP.CP_ExecutionMark.Slot
  local Size = Slot:GetSize()
  local AllLen = Size.X
  local MaxCount = 3
  local FlagWidth = 12
  local PosY = 0
  local WidgetNamePrefix = "UMG_StaggerMark0"
  StaggerTriggerCount = math.max(StaggerTriggerCount or 0, 0)
  for Index = 1, MaxCount do
    local Widget = self.WidgetBP[WidgetNamePrefix .. Index]
    if Widget then
      if Index <= StaggerTriggerCount then
        local PointSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(Widget)
        if PointSlot then
          local CurPosX = AllLen / (StaggerTriggerCount + 1) * Index
          Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
          PointSlot:SetPosition(UE.FVector2D(CurPosX - FlagWidth * 0.5, PosY))
        end
      else
        Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
end

function c_UMG_Ashley_Boss_HealthWidget_V2:CheckStaggerTrigger(StunPercent)
  if self.CurStaggerTriggerCount <= 0 then
    return
  end
  if StunPercent <= self.CurStunPercent then
    return
  end
  local TriggerIndex = math.floor(StunPercent * (self.CurStaggerTriggerCount + 1))
  TriggerIndex = math.min(TriggerIndex, self.CurStaggerTriggerCount)
  if TriggerIndex <= 0 then
    return
  end
  local LastTriggerIndex = math.floor(self.CurStunPercent * (self.CurStaggerTriggerCount + 1))
  if TriggerIndex <= LastTriggerIndex then
    return
  end
  self.WidgetBP:StopAnimation("Teeter")
  self.WidgetBP:PlayAnimation("Teeter")
end

function c_UMG_Ashley_Boss_HealthWidget_V2:SetStunLock(bLockStunValue, StunPercent, IsReset)
  if not self.LastStunLock and bLockStunValue then
    self:SetWidgetLuaBindingValue("Pro_Lock_Percent", StunPercent)
    if self.StunDelayChangeID then
      self.TweenTool:StopTweenNumberValueChange(self.TweenToolRegisterID, self.StunDelayChangeID)
    end
    local IsDecStun = StunPercent < self.CurStunPercent
    local DelayLockPercent = (1 == StunPercent or IsDecStun) and StunPercent or self.WidgetBinding.Pro_Normal_Percent
    self:SetWidgetLuaBindingValue("Pro_LockDelay_Percent", DelayLockPercent)
    self.WidgetBP:StopAnimation("LockStun_Out")
    self.WidgetBP:StopAnimation("LockStun_In")
    self.WidgetBP:PlayAnimation("LockStun_In")
    _SP.Logger.Log("c_UMG_Ashley_Boss_HealthWidget_V2 SetStunLock: bLockStunValue:" .. tostring(bLockStunValue) .. " StunPercent:" .. tostring(StunPercent) .. " DelayLockPercent:" .. tostring(DelayLockPercent))
  elseif IsReset then
    local EndTime = self.WidgetBP.LockStun_Out:GetEndTime()
    self.WidgetBP:PlayAnimation("LockStun_Out", EndTime - 0.001, 1)
  elseif self.LastStunLock and not bLockStunValue then
    self.WidgetBP:StopAnimation("LockStun_In")
    self.WidgetBP:StopAnimation("LockStun_Out")
    self.WidgetBP:PlayAnimation("LockStun_Out")
    local IsDecStun = StunPercent < self.CurStunPercent
    if not IsDecStun then
      self:UpdateStunPercentDelay()
    end
    _SP.Logger.Log("c_UMG_Ashley_Boss_HealthWidget_V2 SetStunLock: bLockStunValue:" .. tostring(bLockStunValue) .. " StunPercent:" .. tostring(StunPercent))
  end
  self.LastStunLock = bLockStunValue
end

function c_UMG_Ashley_Boss_HealthWidget_V2:SetCanNotStun(bCanNotStun, IsReset)
  if not self.LastCanStun and bCanNotStun then
    self.WidgetBP:StopAnimation("NotStun_Out")
    self.WidgetBP:StopAnimation("NotStun_In")
    self.WidgetBP:PlayAnimation("NotStun_In")
    self.WidgetBP.CP_ExecutionMark:SetVisibility(UE.ESlateVisibility.Collapsed)
  elseif IsReset then
    local EndTime = self.WidgetBP.NotStun_Out:GetEndTime()
    self.WidgetBP:PlayAnimation("NotStun_Out", EndTime - 0.001, 1)
  elseif self.LastCanStun and not bCanNotStun then
    self.WidgetBP:StopAnimation("NotStun_In")
    self.WidgetBP:StopAnimation("NotStun_Out")
    self.WidgetBP:PlayAnimation("NotStun_Out")
  end
  if not bCanNotStun and not self.IsStuning and not self.IsWeaking then
    self.WidgetBP.CP_ExecutionMark:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.LastCanStun = bCanNotStun
end

function c_UMG_Ashley_Boss_HealthWidget_V2:SetStunPercent(StunPercent)
  if self.IsStuning or self.IsWeaking then
    return
  end
  self.StunAddChangeTimer:Reset()
  StunPercent = StunPercent or 0
  if StunPercent <= 0 then
    self:SycnCurStunBar(0)
  elseif StunPercent < self.CurStunPercent then
    self:SycnCurStunBar(StunPercent)
    self:SetWidgetLuaBindingValue("Pro_Lock_Percent", StunPercent)
    self:SetWidgetLuaBindingValue("Pro_LockDelay_Percent", StunPercent)
  else
    self:CheckStaggerTrigger(StunPercent)
    self.CurStunPercent = StunPercent
    self.WidgetBP:PlayAnimation("Stun_Hit")
    if not self.LastStunLock then
      self.StunAddChangeTimer:Start(false, self.WidgetBP.DelayTime)
    end
    self:SetWidgetLuaBindingValue("Pro_Hit_Percent", StunPercent)
    self:SetWidgetLuaBindingValue("Slider_Delay_1_Value", StunPercent)
  end
end

function c_UMG_Ashley_Boss_HealthWidget_V2:UpdateStunPercentDelay()
  if self.TweenTool and self.TweenToolRegisterID then
    if self.StunDelayChangeID then
      self.TweenTool:StopTweenNumberValueChange(self.TweenToolRegisterID, self.StunDelayChangeID)
    end
    local StartPercent = self.WidgetBinding.Pro_Normal_Percent or 0
    self.StunDelayChangeID = self.TweenTool:TweenNumberValueChange(self.TweenToolRegisterID, StartPercent, self.CurStunPercent, self.WidgetBP.DelayUpdateTime, 0, self.OnStunLerpUpdate, self.OnStunLerpFinished)
  end
end

function c_UMG_Ashley_Boss_HealthWidget_V2:OnStunLerpUpdate(Value)
  self:SetDelayStunPercent(Value)
end

function c_UMG_Ashley_Boss_HealthWidget_V2:OnStunLerpFinished(Value)
  self:SetDelayStunPercent(Value)
end

function c_UMG_Ashley_Boss_HealthWidget_V2:SycnCurStunBar(StunPercent)
  if nil ~= StunPercent then
    self.CurStunPercent = StunPercent
  end
  self:SetWidgetLuaBindingValue("Slider_Delay_1_Value", self.CurStunPercent)
  self:SetWidgetLuaBindingValue("Pro_Hit_Percent", self.CurStunPercent)
  self:SetDelayStunPercent(self.CurStunPercent)
  self:SetWidgetLuaBindingValue("Pro_Lock_Percent", self.CurStunPercent)
  self:SetWidgetLuaBindingValue("Pro_LockDelay_Percent", self.CurStunPercent)
end

function c_UMG_Ashley_Boss_HealthWidget_V2:SetDelayStunPercent(DelayStunPercent)
  self:SetWidgetLuaBindingValue("Pro_Normal_Percent", DelayStunPercent)
end

function c_UMG_Ashley_Boss_HealthWidget_V2:SetStunDecrease()
  if self.battlefield_ashleyboss == nil or not self.IsStuning then
    return
  end
  local StunPercent = self.battlefield_ashleyboss:GetStunRemainingTimePercent()
  self:SetWidgetLuaBindingValue("Pro_Dizziness_Percent", StunPercent)
end

function c_UMG_Ashley_Boss_HealthWidget_V2:StartStunHighLight()
  self.IsStuning = true
  self:SetWidgetLuaBindingValue("Pro_Hit_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Pro_Normal_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Slider_Delay_1_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Ashley_Boss_HealthWidget_V2:StopStunHighLight(IsInit, IsExecuteTarget)
  self.IsStuning = false
  self:SycnCurStunBar(0)
  self:SetWidgetLuaBindingValue("Pro_Hit_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Pro_Normal_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Slider_Delay_1_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  if IsInit then
    self.WidgetBP.Panel_Dizziness:SetRenderOpacity(0)
    self.WidgetBP.Health_Stun:SetRenderOpacity(0)
  elseif IsExecuteTarget then
    self.WidgetBP:PlayAnimation("ExecuteGet_Out")
  else
    self.WidgetBP:PlayAnimation("Execute_Out")
  end
  self.WidgetBP.CP_ExecutionMark:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Ashley_Boss_HealthWidget_V2:StartWeak()
  self.IsWeaking = true
  self.StunAddChangeTimer:Reset()
  if self.StunDelayChangeID then
    self.TweenTool:StopTweenNumberValueChange(self.TweenToolRegisterID, self.StunDelayChangeID)
  end
  self.WidgetBP:StopAnimation("Teeter")
  self:SycnCurStunBar(0)
  self.WidgetBP:PlayAnimation("Weakness_In")
  self.WidgetBP.CP_ExecutionMark:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_Ashley_Boss_HealthWidget_V2:EndWeak()
  self.IsWeaking = false
  self.WidgetBP:StopAnimation("Weakness_Hit_Black")
  self.WidgetBP:StopAnimation("Weakness_Hit_White")
  self.WidgetBP:StopAnimation("Weakness_Execute")
  self.WidgetBP:StopAnimation("Weakness_In")
end

function c_UMG_Ashley_Boss_HealthWidget_V2:UpdateWeakChange(WeekPercent, WeakMaxAttackedCount)
  if not self.IsWeaking then
    return
  end
  if WeekPercent > self.WeekPercent then
    self.WidgetBP:PlayAnimation("Weakness_Hit_White")
  end
  if WeakMaxAttackedCount > self.CurWeakMaxAttackedCount and self.IsPlayingWeakDark == false then
    self.IsPlayingWeakDark = true
    self.WidgetBP:PlayAnimation("Weakness_Hit_Black")
  end
  self.CurWeakMaxAttackedCount = WeakMaxAttackedCount
  self.WeekPercent = WeekPercent
  if self.WeakCurve == nil then
    self.WeakCurve = self.ParentSubModule:GetSubModuleSystem("BossHealth").WeakCurve
  end
  if self.WeakCurve then
    local V = self.WeakCurve:GetVectorValue(1 - WeekPercent)
    self.WidgetBP.Weakness_Node:SetRenderScale(UE.FVector2D(V.X, V.Y))
  end
end

function c_UMG_Ashley_Boss_HealthWidget_V2:Weakness_Hit_Black_OnAnimationEnd()
  self.IsPlayingWeakDark = false
end

function c_UMG_Ashley_Boss_HealthWidget_V2:SetDamageMultipleInfo(DamageMultiple, bPursueDamageActive)
  local DamageMultipleText = math.floor(DamageMultiple * 100)
  local CurrentDamageMultipleText = math.floor(self.LastDamageMultipleValue * 100)
  if self.bPursueDamageActive ~= bPursueDamageActive then
    if false == bPursueDamageActive then
      self.WidgetBP:PlayAnimation("Damage_In")
    else
      self.WidgetBP:PlayAnimation("Damage_Switch")
    end
  elseif self.LastDamageMultipleValue ~= DamageMultiple and CurrentDamageMultipleText ~= DamageMultipleText then
    self.WidgetBP:PlayAnimation("Damage_Growth")
  end
  self.bPursueDamageActive = bPursueDamageActive
  self.LastDamageMultipleValue = DamageMultiple
  local Suffix, Scale
  if not self.bPursueDamageActive then
    Suffix = "_Silver"
    Scale = UE.FVector2D(0.64, 0.64)
  else
    Suffix = "_Gold"
    Scale = UE.FVector2D(0.85, 0.85)
  end
  self.WidgetBP.Overlay_Damage:SetRenderScale(Scale)
  local DisplayStr = "x" .. DamageMultipleText .. "%"
  local Parts = {}
  for i = 1, #DisplayStr do
    Parts[#Parts + 1] = "<img id=\"" .. DisplayStr:sub(i, i) .. Suffix .. "\"/>"
  end
  self.WidgetBP.SPRich_Damage:SetText(table.concat(Parts))
end

function c_UMG_Ashley_Boss_HealthWidget_V2:ResetBuffData()
  self.BuffList = {}
  self.LastBuffData = {}
  self.RemovedBuffIDList = {}
  self.IsFinishInit = nil
end

function c_UMG_Ashley_Boss_HealthWidget_V2:RebuildBuffList(InBuffList)
  local NewBuffList = {}
  local LastBuffDataMap = self.LastBuffData or {}
  local NewBuffDataMap = {}
  local RemovedBuffIDMap = {}
  local LuaIndex = 0
  for Index, BuffData in ipairs(InBuffList) do
    local BuffID = BuffData.BuffEffectID
    if BuffID and 0 ~= BuffID then
      local BuffExpireTime = 0
      if BuffData.OutsideBuffData == nil then
        BuffExpireTime = BuffData.LifeExpireTime
      elseif -1 ~= BuffData.LifeTime then
        BuffExpireTime = BuffData.LifeExpireTime
      else
        BuffExpireTime = BuffData.LifeTime
      end
      local BuffLifeTime = BuffData.LifeTime
      local BuffPercent = 0 ~= BuffLifeTime and BuffExpireTime / BuffLifeTime or 0
      local LastBuffData = LastBuffDataMap[BuffID]
      local BuffInfo = {
        BuffID = BuffID,
        BuffLevel = BuffData.BuffGrade,
        BuffPercent = BuffPercent,
        LastBuffLevel = LastBuffData and LastBuffData.BuffLevel or -1,
        LastBuffPercent = LastBuffData and LastBuffData.BuffPercent or 0,
        IsNewBuff = nil == LastBuffData
      }
      LuaIndex = LuaIndex + 1
      NewBuffList[LuaIndex] = BuffInfo
      NewBuffDataMap[BuffID] = {
        BuffLevel = BuffInfo.BuffLevel,
        BuffPercent = BuffInfo.BuffPercent,
        Index = LuaIndex
      }
    end
  end
  for BuffID, LastBuffData in pairs(LastBuffDataMap) do
    if not NewBuffDataMap[BuffID] then
      RemovedBuffIDMap[LastBuffData.Index] = BuffID
    end
  end
  self.LastBuffData = NewBuffDataMap
  self.RemovedBuffIDList = RemovedBuffIDMap
  return NewBuffList
end

function c_UMG_Ashley_Boss_HealthWidget_V2:UpdateBuffDataOptimize(BuffUIData)
  if self.IsFinishInit == false then
    return
  end
  if not BuffUIData then
    if 0 ~= #self.BuffList then
      self:ResetBuffData()
      self.WidgetBP.List_Buff:BP_ResetItems(0)
    end
    return
  end
  local BuffList = BuffUIData:ToTable()
  local InBuffList = self:RebuildBuffList(BuffList)
  local NewBuffNum = #InBuffList
  local OldBuffNum = #self.BuffList
  local WidgetNum = self.WidgetBP.List_Buff:GetEntryListNum()
  if NewBuffNum ~= OldBuffNum or WidgetNum ~= NewBuffNum then
    self.BuffList = InBuffList
    self.IsFinishInit = false
    local RemoveNum = _SP.CountOfTableValue(self.RemovedBuffIDList)
    if RemoveNum > 0 then
      for Index, _ in pairs(self.RemovedBuffIDList) do
        self.WidgetBP.List_Buff:RemoveItemByAnim(Index - 1, "Common_Out", 0.25, 0)
      end
    else
      self.WidgetBP.List_Buff:BP_ResetItems(NewBuffNum)
    end
    if 0 == NewBuffNum then
      self:BindEvent_List_Buff_BP_OnListInitFinished()
      self.LastBuffData = {}
    end
  else
    for Index = 1, NewBuffNum do
      self:UpdateBuffChildData(Index, InBuffList[Index])
    end
    self.BuffList = InBuffList
  end
end

function c_UMG_Ashley_Boss_HealthWidget_V2:OnRemoveBuffListEntry()
  if 0 ~= #self.BuffList then
    self.IsFinishInit = false
  end
  self.WidgetBP.List_Buff:BP_ResetItems(#self.BuffList)
end

function c_UMG_Ashley_Boss_HealthWidget_V2:BindEvent_List_Buff_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  if not Index then
    _SP.Logger.LogWarn("c_UMG_Ashley_Boss_HealthWidget_V2:BindEvent_List_Buff_BP_OnEntryInitialized Index is nil")
    return
  end
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_Ashley_Boss_HealthWidget_V2:BindEvent_List_Buff_BP_OnEntryInitialized EntryController is nil")
    return
  end
  EntryController:InitWidget()
  local LuaIndex = Index + 1
  local BuffData = self.BuffList[LuaIndex]
  if BuffData then
    local BuffConfig = self.BuffUITableData and self.BuffUITableData[BuffData.BuffID]
    if not BuffConfig then
      _SP.Logger.Log("c_UMG_Ashley_Boss_HealthWidget_V2:InitBuffListEntry BuffConfig is nil, BuffID:" .. BuffData.BuffID)
      Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
      return
    end
    local Icon = self:GetLoadBuffIcon(BuffData.BuffID, BuffConfig.IconPath)
    EntryController:UpdateBuffChildData(BuffData, Icon, true)
  else
    _SP.Logger.LogWarn("c_UMG_Ashley_Boss_HealthWidget_V2:InitBuffListEntry BuffData is nil")
  end
end

function c_UMG_Ashley_Boss_HealthWidget_V2:BindEvent_List_Buff_BP_OnListInitFinished()
  self.IsFinishInit = true
end

function c_UMG_Ashley_Boss_HealthWidget_V2:UpdateBuffChildData(LuaIndex, NewBuffData)
  local Widget = self.WidgetBP.List_Buff:GetEntryWidgetFromItem(LuaIndex - 1)
  if Widget then
    local EntryController = self.ViewModel:GetWidgetLuaObjectByUserWidget(Widget)
    if EntryController then
      local OldBuffData = self.BuffList[LuaIndex]
      local IsSameBuff = OldBuffData and OldBuffData.BuffID == NewBuffData.BuffID
      local Icon
      if not IsSameBuff then
        local BuffConfig = self.BuffUITableData and self.BuffUITableData[NewBuffData.BuffID]
        if BuffConfig then
          Icon = self:GetLoadBuffIcon(NewBuffData.BuffID, BuffConfig.IconPath)
        else
          _SP.Logger.LogWarn("c_UMG_Ashley_Boss_HealthWidget_V2:UpdateBuffChildData BuffConfig is nil, BuffID:" .. NewBuffData.BuffID)
        end
      end
      EntryController:UpdateBuffChildData(NewBuffData, Icon, not IsSameBuff)
    else
      _SP.Logger.LogWarn("c_UMG_Ashley_Boss_HealthWidget_V2:UpdateBuffChildData EntryController is nil")
    end
  end
end

function c_UMG_Ashley_Boss_HealthWidget_V2:GetLoadBuffIcon(BuffID, BuffIconPath)
  if not BuffIconPath then
    _SP.Logger.Log("c_UMG_Ashley_Boss_HealthWidget_V2:GetLoadBuffIcon BuffIconPath is nil, BuffID: " .. BuffID)
    return
  end
  local _BuffIcon = self.BuffIcon[BuffID]
  local Handle
  if not _BuffIcon then
    Handle, _BuffIcon = _SP.UIManager.UIItemBPManager:SyncLoadAsset(self.ControllerID, BuffIconPath)
    self.BuffIcon[BuffID] = _BuffIcon
    self.BuffIconHandle[#self.BuffIconHandle + 1] = Handle
    self.WidgetBP.TextureRefs:Add(_BuffIcon)
  end
  return _BuffIcon
end

function c_UMG_Ashley_Boss_HealthWidget_V2:ResetElementData()
  self.ElementList = {}
  self.LastElementData = {}
  self.RemovedElementIDList = {}
  self.IsFinishElement = nil
  self.WidgetBP.Img_ElementBg:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_Ashley_Boss_HealthWidget_V2:ReBuildElementData(ElementTable, EnterEventMap)
  local NewElementList = {}
  local LastElementDataMap = self.LastElementData or {}
  local NewElementDataMap = {}
  local RemovedElementIDMap = {}
  local LuaIndex = 0
  for _, ElementData in ipairs(ElementTable) do
    if EnterEventMap[ElementData.SpecialStateType] == true or ElementData.TriggeredEffectLayerCount > 0 or ElementData.CurrentPercentage > 0 then
      local ElementType = tonumber(ElementData.SpecialStateType)
      local ElementID = self.ParentSubModule.SubModuleConfig.ElementIndexTable[ElementType]
      if ElementID then
        LuaIndex = LuaIndex + 1
        local LastElementData = LastElementDataMap[ElementID]
        local NewElementData = {
          ElementID = ElementID,
          MaxLevel = -1,
          Percent = ElementData.CurrentPercentage / 10000,
          TimePercent = ElementData.TriggeredEffectDurationPercentage or -1,
          LastLevel = LastElementData and LastElementData.Level or 0,
          LastPercent = LastElementData and LastElementData.Percent or 0,
          LastTimePercent = LastElementData and LastElementData.TimePercent or 0,
          Level = ElementData.TriggeredEffectLayerCount,
          IsNewElement = nil == LastElementData
        }
        NewElementList[LuaIndex] = NewElementData
        NewElementDataMap[ElementID] = {
          Level = NewElementData.Level,
          Percent = NewElementData.Percent,
          TimePercent = NewElementData.TimePercent,
          Index = LuaIndex
        }
      else
        _SP.Logger.Log("c_UMG_Ashley_Boss_HealthWidget_V2:UpdateAbnormalState BuffIndex is nil, ElementType = %s", tostring(ElementType))
      end
    end
  end
  for ElementID, LastElementData in pairs(LastElementDataMap) do
    if not NewElementDataMap[ElementID] then
      RemovedElementIDMap[LastElementData.Index] = ElementID
    end
  end
  self.LastElementData = NewElementDataMap
  self.RemovedElementIDList = RemovedElementIDMap
  return NewElementList
end

function c_UMG_Ashley_Boss_HealthWidget_V2:UpdateElementStateOptimize(ElementStates, EnterEventList)
  if not ElementStates or not EnterEventList then
    if 0 ~= #self.ElementList then
      self:ResetElementData()
      self.WidgetBP.List_Element:BP_ResetItems(0)
    end
    return
  end
  local ElementStateTable = ElementStates:ToTable()
  local EnterEventTable = EnterEventList:ToTable()
  local EnterEventMap = {}
  for _, StateType in ipairs(EnterEventTable) do
    EnterEventMap[StateType] = true
  end
  local NewElementList = self:ReBuildElementData(ElementStateTable, EnterEventMap)
  local NewElementNum = #NewElementList
  local OldElementNum = #self.ElementList
  local EntryNum = self.WidgetBP.List_Element:GetEntryListNum()
  if NewElementNum ~= OldElementNum or EntryNum ~= NewElementNum then
    self.ElementList = NewElementList
    if self.IsFinishElement == false then
      return
    end
    self.IsFinishElement = false
    local RemoveNum = _SP.CountOfTableValue(self.RemovedElementIDList)
    if RemoveNum > 0 then
      for Index, ElementID in pairs(self.RemovedElementIDList) do
        self.WidgetBP.List_Element:RemoveItemByAnim(Index - 1, "Common_Out", 0.25, 0)
        _SP.Logger.Log("c_UMG_Ashley_Boss_HealthWidget_V2, c_UMG_Common_Element:UpdateAbnormalState Remove Index = %s, ElementID = %s", tostring(Index), tostring(ElementID))
      end
    else
      self.WidgetBP.List_Element:BP_ResetItems(NewElementNum)
      _SP.Logger.Log("c_UMG_Ashley_Boss_HealthWidget_V2, c_UMG_Common_Element:UpdateAbnormalState NewElementNum = %s, OldNum = %s", tostring(NewElementNum), tostring(OldElementNum))
    end
    if 0 == NewElementNum then
      self.LastElementData = {}
      self.WidgetBP.Img_ElementBg:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      self.WidgetBP.Img_ElementBg:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  else
    for Index = 1, NewElementNum do
      self:UpdateElementWidget(Index, NewElementList[Index])
    end
    self.ElementList = NewElementList
  end
end

function c_UMG_Ashley_Boss_HealthWidget_V2:BindEvent_List_Element_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  if not Index then
    _SP.Logger.LogWarn("c_UMG_Ashley_Boss_HealthWidget_V2:BindEvent_List_Element_BP_OnEntryInitialized Index is nil")
    return
  end
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_Ashley_Boss_HealthWidget_V2:BindEvent_List_Element_BP_OnEntryInitialized EntryController is nil")
    return
  end
  local LuaIndex = Index + 1
  EntryController:InitWidget()
  local ElementData = self.ElementList[LuaIndex]
  if ElementData then
    EntryController:UpdateElementData(ElementData, true)
  else
    _SP.Logger.LogWarn("c_UMG_Ashley_Boss_HealthWidget_V2:BindEvent_List_Element_BP_OnEntryInitialized ElementData is nil")
  end
end

function c_UMG_Ashley_Boss_HealthWidget_V2:OnRemoveElementListEntry()
  if 0 ~= #self.ElementList then
    self.IsFinishElement = false
  else
    self.IsFinishElement = true
  end
  _SP.Logger.Log("c_UMG_Ashley_Boss_HealthWidget_V2 c_UMG_Common_Element:OnRemoveElementListEntry num = " .. tostring(#self.ElementList))
  self.WidgetBP.List_Element:BP_ResetItems(#self.ElementList)
end

function c_UMG_Ashley_Boss_HealthWidget_V2:BindEvent_List_Element_BP_OnListInitFinished()
  self.IsFinishElement = true
end

function c_UMG_Ashley_Boss_HealthWidget_V2:UpdateElementWidget(LuaIndex, NewElementData)
  local Widget = self.WidgetBP.List_Element:GetEntryWidgetFromItem(LuaIndex - 1)
  if Widget then
    local EntryController = self.ViewModel:GetWidgetLuaObjectByUserWidget(Widget)
    if EntryController then
      local OldElementData = self.ElementList[LuaIndex]
      local IsSameID = OldElementData and OldElementData.ElementID == NewElementData.ElementID
      EntryController:UpdateElementData(NewElementData, not IsSameID)
    else
      _SP.Logger.LogWarn("c_UMG_Ashley_Boss_HealthWidget_V2:UpdateElementWidget EntryController is nil")
    end
  end
end

function c_UMG_Ashley_Boss_HealthWidget_V2:UpdateVisibility(bShowWidget)
  if bShowWidget then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Ashley_Boss_HealthWidget_V2:TryAddBossHealthDecorator()
  if self.UILoadHandle or not self.battlefield_ashleyboss then
    return
  end
  local StyleID = tonumber(self.battlefield_ashleyboss:GetAshleyHealthBarStyleID())
  if StyleID and StyleID > 0 then
    self:SetDecoratorWidgetByID(StyleID)
  end
end

function c_UMG_Ashley_Boss_HealthWidget_V2:SetDecoratorWidgetByID(InStyleID)
  self:ReleaseUILoaderHandle()
  local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BossHealthBarTable, InStyleID)
  if not Config or not Config.BPPath then
    _SP.Logger.LogCfgError("C_BossHealthBarTable", InStyleID, nil, "C_BossHealthBarTable StyleID:%s not found", tostring(InStyleID))
    return false
  end
  local LuaFile = "Module/CommonSubModule/SubModule_BossHealthBarUI/Controller/c_UMG_BossHealthBar_Decorator_Base"
  local WidgetInfo = {
    WidgetName = "BossHealthBar_Decorator",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerLow,
    WidgetPath = Config.BPPath,
    ZOrder = 0,
    LuaFile = LuaFile
  }
  local WidgetInfoList = {WidgetInfo}
  self.UILoadHandle = _SP.UIManager:RequestUILoadHandle(WidgetInfoList, self.ParentSubModule, "c_UMG_Ashley_Boss_HealthWidget_V2")
  if not self.UILoadHandle then
    _SP.Logger.LogWarn("c_UMG_Ashley_Boss_HealthWidget_V2:SetDecoratorWidgetByID - RequestUILoadHandle failed StyleID:%s", tostring(InStyleID))
    return false
  end
  _SP.Logger.Log("c_UMG_Ashley_Boss_HealthWidget_V2:SetDecoratorWidgetByID StyleID is", tostring(InStyleID))
  self.UILoadHandle:BindWidgetCreatedEvent(self, self.OnDecoratorWidgetCreated)
  self.UILoadHandle:LoadWidget()
  self.UILoadHandle:CreateWidget()
  return true
end

function c_UMG_Ashley_Boss_HealthWidget_V2:OnDecoratorWidgetCreated(ControllerIDList)
  if not ControllerIDList or not ControllerIDList[1] then
    return
  end
  local ControllerID = ControllerIDList[1]
  local Widget = self.ViewModel:GetWidgetBlueprintObjectByID(ControllerID)
  if Widget and self.WidgetBP.Slot_Custom_Health then
    self.WidgetBP.Slot_Custom_Health:ClearChildren()
    self.WidgetBP.Slot_Custom_Health:AddChild(Widget)
  end
  self.ViewModel:OpenWidgetByID(ControllerID)
end

function c_UMG_Ashley_Boss_HealthWidget_V2:ReleaseUILoaderHandle()
  if self.UILoadHandle then
    self.UILoadHandle:ReleaseAll()
    self.UILoadHandle = nil
  end
end

return c_UMG_Ashley_Boss_HealthWidget_V2
