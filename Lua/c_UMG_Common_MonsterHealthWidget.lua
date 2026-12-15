local c_UMG_Common_MonsterHealthWidget = _SP.MakeClass("Module/CommonSubModule/SubModule_SceneWidgetManager/Controller/SceneWidgetControllerBase")

function c_UMG_Common_MonsterHealthWidget:OnInitialize()
  self.bDisableAllAnimation = false
  self.ItemImgHandle = {}
  self.bPursueDamageActive = false
  local MonsterHealthWidgetSystem = self.ParentSubModule:GetSubModuleSystem("MonsterHealthWidgetSystem")
  MonsterHealthWidgetSystem:RegisterMonsterHealthWidgetController(self.ActorID, self, self.SceneWidgetComponentID)
  local HealthWidgetData = MonsterHealthWidgetSystem:GetHealthWidgetData(self.ActorID)
  if HealthWidgetData and HealthWidgetData.StunBarData then
    self.CurStaggerTriggerCount = HealthWidgetData.StunBarData.StaggerTriggerCount or 0
  else
    self.CurStaggerTriggerCount = 0
  end
  self:SetStaggerTriggerFlag(self.CurStaggerTriggerCount)
  self.LastBuffNum = 0
  self.BuffEntryRemoveBind = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_Buff.BP_OnItemRemoveEnd, self, self.OnRemoveBuffListEntry)
  self.ElementEntryRemoveBind = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_Element.BP_OnItemRemoveEnd, self, self.OnRemoveElementListEntry)
  self.StunUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BattleStunUITable)
  self.OnFastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
  self.ElementList = {}
  self.ElementEntryControllerIDList = {}
  self.NewElementDataMapCache = {}
  self.ElementListCache = {}
  self.BuffList = {}
  self.BuffIcon = {}
  self.BuffColorMap = {
    [1] = "B2F47F",
    [2] = "B3443C",
    [3] = "FFE089",
    [4] = "61EAFF"
  }
  self.GuideWidgetSizeBoxHeight = 850
  self.EStunState = {
    UnStun = 0,
    Stun = 1,
    Weak = 2
  }
  self.CanBeExecuted = false
  self.IsDoExecute = false
  self.LastStunState = self.EStunState.UnStun
  self.LastPursueDamageRate = 1
  self.LastPursueDamageActive = false
  self.IsHardLock = false
  self.LastStunPercent = 0
  self.DelayStartStunPencent = 0
  self.DelayEndStunPencent = 0
  self.StunUpdateTime = self.WidgetBP.DelayTime
  self.AccStunUpdateTime = 0
  self.StunDelayUpdateTime = self.WidgetBP.DelayUpdateTime
  self.AccStunDelayUpdateTime = 0
  self.DelayStartUpdate = false
  self.LastHealthPercent = 1
  self.DelayStartHealthPencent = 1
  self.DelayEndHealthPencent = 1
  self.HealthUpdateTime = self.WidgetBP.DelayTime
  self.AccHealthUpdateTime = 0
  self.HealthDelayUpdateTime = self.WidgetBP.DelayUpdateTime
  self.AccHealthDelayUpdateTime = 0
  self.HealthDelayStartUpdate = false
  self.IsHealthVibratePlaying = false
  self.LastWeakMaxAttackedCount = -1
  self.IsPlayingWeakDark = false
  self.HP_Percent = -1
  self.MaxHP = 0
  self.LastHPLock = false
  self.LastStunLock = false
  self.LastCanStun = false
  self.WidgetBP.Pro_LockDelay:SetPercent(0)
  self.WidgetBP.Pro_Lock:SetPercent(0)
  self.WidgetBP.ProgressBar_HealthLock:SetPercent(0)
  self.WidgetBP.ProgressBar_HealthLock_Delay:SetPercent(0)
  self.WeakCurve = MonsterHealthWidgetSystem.WeakCurve
  self.TweenTool = self:GetOtherSubModule("TweenTool")
  self.HightLightMat = self.WidgetBP.Image_Shield_Line:GetDynamicMaterial()
  self.ShieldBorderRangeMin = self.WidgetBP.ShieldBorderRangeMin or 0
  self.ShieldBorderRangeMax = self.WidgetBP.ShieldBorderRangeMax or 1
  self.CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self:ResetBuffData()
  self:ResetElementData()
  _SP.Logger:Log("c_UMG_Common_MonsterHealthWidget OnInitialize")
end

function c_UMG_Common_MonsterHealthWidget:OnUnInitialize()
  self.ParentSubModule:GetSubModuleSystem("MonsterHealthWidgetSystem"):UnRegisterMonsterHealthWidgetController(self.ActorID)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.BuffEntryRemoveBind)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.ElementEntryRemoveBind)
  for k, v in pairs(self.ItemImgHandle) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(v)
  end
  if self.OnFastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.OnFastCoreTickHandle)
    self.OnFastCoreTickHandle = nil
  end
  self.ItemImgHandle = {}
  self.BuffIcon = {}
  if self.TweenTool then
    self.TweenTool:UnregisterTweenTool(self.TweenToolRegisterID)
    self.TweenTool = nil
  end
  self:ReleaseUILoaderHandle()
end

function c_UMG_Common_MonsterHealthWidget:OnShow()
  self.bPursueDamageActive = false
  self.LastPursueDamageActive = false
  self.LastPursueDamageRate = 1
  self:SetDamageMultipleInfo(1)
  self.WidgetBP.Panel_Dizziness:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Pro_Hit:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.Pro_Hit:SetPercent(0)
  self.WidgetBP.Pro_Normal:SetPercent(0)
  self.WidgetBP.Image_Ellipsis_1:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.ProgressBar_HealthReduceBar:SetPercent(1)
  self.WidgetBP.ProgressBar_HealthBar:SetPercent(1)
  if self.TweenTool then
    self.TweenToolRegisterID = self.TweenTool:RegisterTweenTool(self)
  end
  self.WidgetBP.CP_ExecutionMark:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if not self.LastHPLock then
    self.WidgetBP:PlayAnimation("LockHP_Out", self.WidgetBP.LockHP_Out:GetEndTime() - 0.001, 1)
  end
  if not self.LastStunLock then
    self.WidgetBP:PlayAnimation("LockStun_Out", self.WidgetBP.LockStun_Out:GetEndTime() - 0.001, 1)
  end
  if not self.LastCanStun then
    self.WidgetBP:PlayAnimation("NotStun_Out", self.WidgetBP.LockStun_Out:GetEndTime() - 0.001, 1)
  end
end

function c_UMG_Common_MonsterHealthWidget:OnHidden()
  if self.TweenTool then
    self.TweenTool:UnregisterTweenTool(self.TweenToolRegisterID)
  end
  self.WidgetBP.List_Buff:ClearItems()
  self.WidgetBP.List_Element:ClearItems()
  self:ResetBuffData()
  self:ResetElementData()
end

function c_UMG_Common_MonsterHealthWidget:UpdateHealthBar(HealthBarData)
  if nil == HealthBarData then
    return
  end
  local HP_Percent = HealthBarData.HP_Percent
  local CurHP = HealthBarData.HP
  self.MaxHP = HealthBarData.MAXHP or 0
  if 0 == self.MaxHP then
    HP_Percent = 0
  else
    HP_Percent = CurHP / self.MaxHP
  end
  local IsLockHP = HealthBarData.bLockHP
  self:SetHPLock(IsLockHP, HP_Percent)
  if self.LastHealthPercent ~= HP_Percent then
    self.WidgetBP:PlayAnimation("Health_Hit")
    if self.IsHealthVibratePlaying == false then
      self.IsHealthVibratePlaying = true
      self.WidgetBP:PlayAnimation("Health_Vibrate")
    end
    self.WidgetBP.ProgressBar_HealthBar:SetPercent(HP_Percent)
    self.WidgetBP.Slider_Delay:SetValue(HP_Percent)
    self.IsDeath = 0 == HP_Percent
    self.AccHealthUpdateTime = 0
    self.LastHealthPercent = HP_Percent
  end
end

function c_UMG_Common_MonsterHealthWidget:SetHPLock(IsLockHP, HP_Percent)
  if not self.LastHPLock and IsLockHP then
    self.WidgetBP.ProgressBar_HealthLock:SetPercent(HP_Percent)
    local CurDelayPercent = self.WidgetBP.ProgressBar_HealthReduceBar.Percent
    self.WidgetBP:StopAnimation("LockHP_Out")
    self.WidgetBP:StopAnimation("LockHP_In")
    self.WidgetBP:PlayAnimation("LockHP_In")
  elseif self.LastHPLock and not IsLockHP then
    self.WidgetBP:StopAnimation("LockHP_In")
    self.WidgetBP:StopAnimation("LockHP_Out")
    self.WidgetBP:PlayAnimation("LockHP_Out")
  end
  self.LastHPLock = IsLockHP
end

function c_UMG_Common_MonsterHealthWidget:UpdateShieldUI(ShieldUIData)
  if not ShieldUIData then
    return
  end
  if self.TweenToolRegisterID and self.TweenTool then
    self.TweenTool:StopTweenProgressBarAnim(self.TweenToolRegisterID, self.WidgetBP.ProgressBar_Shield)
    if self.TweenValueChangeID then
      self.TweenTool:StopTweenNumberValueChange(self.TweenToolRegisterID, self.TweenValueChangeID)
      self.TweenValueChangeID = nil
    end
  end
  local curShield = ShieldUIData.CurShieldValue
  local maxHp = self.MaxHP
  local percent = 0
  if curShield and maxHp and maxHp > 0 then
    percent = curShield / maxHp
  end
  local BorderPercent = UE.UKismetMathLibrary.Lerp(self.ShieldBorderRangeMin, self.ShieldBorderRangeMax, percent)
  if percent >= 1 then
    BorderPercent = 1
  end
  if self.curShield and self.curShield > 0 and curShield <= 0 then
    self.WidgetBP.Image_Shield_Line:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP:PlayAnimation("Shield_Out")
  elseif (not self.curShield or self.curShield <= 0) and curShield > 0 then
    self.WidgetBP.CanvasPanel_Shield:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP:PlayAnimation("Shield_In")
  end
  if self.TweenToolRegisterID and self.TweenTool and curShield > 0 then
    self.TweenTool:TweenProgressBarPercent(self.TweenToolRegisterID, self.WidgetBP.ProgressBar_Shield, percent, 0.1)
    self.TweenTool:TweenProgressBarPercent(self.TweenToolRegisterID, self.WidgetBP.ProgressBar_ShieldBorder, BorderPercent, 0.1)
    self.WidgetBP.Image_Shield_Line:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.TweenValueChangeID = self.TweenTool:TweenNumberValueChange(self.TweenToolRegisterID, self.WidgetBP.ProgressBar_Shield.Percent, percent, 0.1, 0, self.UpdateShieldHighLightPercent)
  end
  if curShield and maxHp then
    if curShield >= maxHp and not self.bIsShieldInHighLight then
      self.WidgetBP:StopAnimation("Shield_Light_Out")
      self.WidgetBP:PlayAnimation("Shield_Light_In")
      self.bIsShieldInHighLight = true
    elseif curShield < maxHp and self.bIsShieldInHighLight then
      self.WidgetBP:StopAnimation("Shield_Light_In")
      self.WidgetBP:PlayAnimation("Shield_Light_Out")
      self.bIsShieldInHighLight = false
    end
  end
  if ShieldUIData.IsTotalShieldBrokenByDamage and self.bIsTotalShieldBrokenByDamage ~= ShieldUIData.IsTotalShieldBrokenByDamage then
    self.WidgetBP:StopAnimation("Shield_Out")
    self.WidgetBP:PlayAnimation("Shield_Broken")
  end
  self.bIsTotalShieldBrokenByDamage = ShieldUIData.IsTotalShieldBrokenByDamage
  self.curShield = curShield
end

function c_UMG_Common_MonsterHealthWidget:UpdateShieldHighLightPercent(CurPercent)
  if self.HightLightMat then
    self.HightLightMat:SetScalarParameterValue("Percent", CurPercent)
  end
end

function c_UMG_Common_MonsterHealthWidget:Weakness_Hit_Black_OnAnimationEnd()
  self.IsPlayingWeakDark = false
end

function c_UMG_Common_MonsterHealthWidget:Health_Vibrate_OnAnimationEnd()
  self.IsHealthVibratePlaying = false
end

function c_UMG_Common_MonsterHealthWidget:UpdateStunBar(StunBarData)
  if nil == StunBarData then
    return
  end
  local StaggerTriggerCount = StunBarData.StaggerTriggerCount
  local Stun_Percent = StunBarData.Stun_Percent
  local Stunned_Percent = StunBarData.Stunned_Percent
  local IsStun = StunBarData.IsStun
  local CanBeExecuted = StunBarData.CanBeExecuted
  local IsNormalWeak = StunBarData.IsNormalWeak or StunBarData.IsRecoveringWeak
  local PursueDamageRate = StunBarData.PursueDamageRate
  local WeakMaxAttackedCount = StunBarData.WeakMaxAttackedCount
  self.bPursueDamageActive = StunBarData.bPursueDamageActive
  local bLockStunValue = StunBarData.bLockStunValue and not IsNormalWeak and not IsStun
  local bCanNotStun = StunBarData.bCanNotStun and not IsNormalWeak and not IsStun
  if not self.LastStunLock and bLockStunValue then
    self.WidgetBP.Pro_Lock:SetPercent(IsNormalWeak and 1 or Stun_Percent)
    local CurDelayPercent = self.WidgetBP.Pro_Normal.Percent
    local IsDecStun = Stun_Percent < self.LastStunPercent
    self.WidgetBP.Pro_LockDelay:SetPercent((1 == Stun_Percent or IsDecStun) and Stun_Percent or CurDelayPercent)
    self.WidgetBP:StopAnimation("LockStun_Out")
    self.WidgetBP:StopAnimation("LockStun_In")
    self.WidgetBP:PlayAnimation("LockStun_In")
  elseif self.LastStunLock and not bLockStunValue then
    self.WidgetBP:StopAnimation("LockStun_In")
    self.WidgetBP:StopAnimation("LockStun_Out")
    self.WidgetBP:PlayAnimation("LockStun_Out")
  end
  self.LastStunLock = bLockStunValue
  if self.CurStaggerTriggerCount ~= StaggerTriggerCount then
    self:SetStaggerTriggerFlag(StaggerTriggerCount)
    self.CurStaggerTriggerCount = StaggerTriggerCount
  end
  local CurStunState = self.EStunState.UnStun
  if false == IsStun and false == IsNormalWeak then
    CurStunState = self.EStunState.UnStun
  end
  if true == IsStun then
    CurStunState = self.EStunState.Stun
  end
  if true == IsNormalWeak then
    CurStunState = self.EStunState.Weak
  end
  if not self.LastCanStun and bCanNotStun then
    self.WidgetBP:StopAnimation("NotStun_Out")
    self.WidgetBP:StopAnimation("NotStun_In")
    self.WidgetBP:PlayAnimation("NotStun_In")
    self.WidgetBP.CP_ExecutionMark:SetVisibility(UE.ESlateVisibility.Collapsed)
  elseif self.LastCanStun and not bCanNotStun then
    self.WidgetBP:StopAnimation("NotStun_In")
    self.WidgetBP:StopAnimation("NotStun_Out")
    self.WidgetBP:PlayAnimation("NotStun_Out")
    if CurStunState == self.EStunState.UnStun then
      self.WidgetBP.CP_ExecutionMark:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
  self.LastCanStun = bCanNotStun
  if self.CanBeExecuted ~= CanBeExecuted then
    self.CanBeExecuted = CanBeExecuted
    if not CanBeExecuted and CurStunState ~= self.EStunState.UnStun then
      self.IsDoExecute = true
    end
  end
  if CurStunState == self.EStunState.Stun then
    if self.LastStunState ~= self.EStunState.Stun then
      self.WidgetBP.Panel_Execute:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.WidgetBP:PlayAnimation("Weakness_Execute")
      self.WidgetBP.CP_ExecutionMark:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.WidgetBP.Panel_Dizziness:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.Pro_Hit:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.WidgetBP.Pro_Normal:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.DelayStartUpdate = false
      self.DelayStartStunPencent = 0
      self.WidgetBP.Pro_Hit:SetPercent(0)
      self.WidgetBP.Pro_Normal:SetPercent(0)
      if CanBeExecuted and self.IsHardLock then
        self.WidgetBP:StopAnimation("Lock_Execute_Out")
        self.WidgetBP:PlayAnimation("Lock_Execute")
      end
    end
    self.WidgetBP.Pro_Dizziness:SetPercent(Stunned_Percent)
  elseif CurStunState == self.EStunState.Weak then
    if self.LastStunState ~= self.EStunState.Weak then
      self.WidgetBP.CP_ExecutionMark:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.WidgetBP.Panel_Dizziness:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.WidgetBP:StopAnimation("Teeter")
      self.WidgetBP:PlayAnimation("Weakness_In")
      if self.IsHardLock then
        self.WidgetBP:StopAnimation("Lock_Execute")
        self.WidgetBP:PlayAnimation("Lock_Execute_Out")
      end
      self.WidgetBP.Panel_Execute:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if nil == self.WeakCurve then
      self.WeakCurve = self.ParentSubModule:GetSubModuleSystem("MonsterHealthWidgetSystem").WeakCurve
    end
    if self.WeakCurve then
      local V = self.WeakCurve:GetVectorValue(1 - Stun_Percent)
      self.WidgetBP.Weakness_Node:SetRenderScale(UE.FVector2D(V.X, V.Y))
    end
    if Stun_Percent > self.LastStunPercent then
      self.WidgetBP:PlayAnimation("Weakness_Hit_White")
    end
    if WeakMaxAttackedCount > self.LastWeakMaxAttackedCount and false == self.IsPlayingWeakDark then
      self.IsPlayingWeakDark = true
      self.WidgetBP:PlayAnimation("Weakness_Hit_Black")
    end
  elseif CurStunState == self.EStunState.UnStun then
    if self.LastStunState ~= self.EStunState.UnStun then
      self.WidgetBP.Panel_Execute:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.WidgetBP.Panel_Dizziness:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.WidgetBP.Pro_Normal:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.Pro_Hit:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.Pro_Hit:SetPercent(0)
      self.WidgetBP.Pro_Normal:SetPercent(0)
      if self.IsDoExecute then
        self.WidgetBP:PlayAnimation("ExecuteGet_Out")
        self.IsDoExecute = false
      else
        self.WidgetBP:PlayAnimation("Execute_Out")
      end
      self.WidgetBP.CP_ExecutionMark:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if self.LastStunPercent ~= Stun_Percent then
      self.DelayStartUpdate = false
      self.WidgetBP.Pro_Normal:SetPercent(self.LastStunPercent)
      self.DelayStartStunPencent = self.LastStunPercent
      self.AccStunUpdateTime = 0
      self.WidgetBP.Pro_Hit:SetPercent(Stun_Percent)
      self.WidgetBP.Slider_Delay_Stun:SetValue(Stun_Percent)
      if Stun_Percent < self.LastStunPercent then
        self.DelayStartStunPencent = Stun_Percent
        self.DelayStartUpdate = false
        self.WidgetBP.Pro_Normal:SetPercent(Stun_Percent)
        self.WidgetBP.Pro_Lock:SetPercent(Stun_Percent)
        self.WidgetBP.Pro_LockDelay:SetPercent(Stun_Percent)
      end
      self:CheckStaggerTrigger(Stun_Percent)
    end
  end
  self.LastDamageMultipleText = math.floor(self.LastPursueDamageRate * 100)
  self.CurDamageMultipleText = math.floor(PursueDamageRate * 100)
  if self.LastDamageMultipleText ~= self.CurDamageMultipleText or self.LastPursueDamageActive ~= self.bPursueDamageActive then
    self:SetDamageMultipleInfo(PursueDamageRate)
  end
  if self.bPursueDamageActive ~= self.LastPursueDamageActive then
    if self.bPursueDamageActive == false then
      self.WidgetBP:PlayAnimation("Damage_In")
    else
      self.WidgetBP:PlayAnimation("Damage_Switch")
    end
  elseif self.LastDamageMultipleText < self.CurDamageMultipleText then
    self.WidgetBP:PlayAnimation("Damage_Growth")
  end
  self.LastStunState = CurStunState
  self.LastStunPercent = Stun_Percent
  self.LastPursueDamageActive = self.bPursueDamageActive
  self.LastPursueDamageRate = PursueDamageRate
  self.LastWeakMaxAttackedCount = WeakMaxAttackedCount
end

function c_UMG_Common_MonsterHealthWidget:SetStaggerTriggerFlag(StaggerTriggerCount)
  local Slot = self.WidgetBP.CP_ExecutionMark.Slot
  local Size = Slot:GetSize()
  local AllLen = Size.X
  local MaxCount = 2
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

function c_UMG_Common_MonsterHealthWidget:CheckStaggerTrigger(StunPercent)
  if self.CurStaggerTriggerCount <= 0 then
    return
  end
  if StunPercent <= self.LastStunPercent then
    return
  end
  local TriggerIndex = math.floor(StunPercent * (self.CurStaggerTriggerCount + 1))
  TriggerIndex = math.min(TriggerIndex, self.CurStaggerTriggerCount)
  if TriggerIndex <= 0 then
    return
  end
  local LastTriggerIndex = math.floor(self.LastStunPercent * (self.CurStaggerTriggerCount + 1))
  if TriggerIndex <= LastTriggerIndex then
    return
  end
  self.WidgetBP:StopAnimation("Teeter")
  self.WidgetBP:PlayAnimation("Teeter")
end

function c_UMG_Common_MonsterHealthWidget:SetDamageMultipleInfo(DamageMultiple)
  local DamageMultipleText = math.floor(DamageMultiple * 100)
  local Suffix, ImageGlowVis, Scale
  if not self.bPursueDamageActive then
    Suffix = "_Silver"
    ImageGlowVis = UE.ESlateVisibility.Collapsed
    Scale = UE.FVector2D(0.64, 0.64)
  else
    Suffix = "_Gold"
    ImageGlowVis = UE.ESlateVisibility.SelfHitTestInvisible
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

function c_UMG_Common_MonsterHealthWidget:OnLoadIcon(DelegateID, IconObject, ImgWidget, ImgWidgetIconName, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("c_UMG_Common_MonsterHealthWidget:OnLoadIcon load failed, ImgWidgetIconName=%s, ErrorCode=%s", tostring(ImgWidgetIconName), tostring(ErrorCode))
    return
  end
  if nil == IconObject then
    _SP.Logger.LogError("c_UMG_Common_MonsterHealthWidget:OnLoadIcon IconObject is nil, ImgWidgetIconName=%s", tostring(ImgWidgetIconName))
    return
  end
  if ImgWidget then
    ImgWidget[ImgWidgetIconName]:SetBrushFromTexture(IconObject)
  end
end

function c_UMG_Common_MonsterHealthWidget:ResetBuffData()
  self.BuffList = {}
  self.LastBuffData = {}
  self.RemovedBuffIDList = {}
  self.IsFinishInit = nil
end

function c_UMG_Common_MonsterHealthWidget:RebuildBuffList(InBuffList)
  local NewBuffList = {}
  local LastBuffDataMap = self.LastBuffData or {}
  local NewBuffDataMap = {}
  local RemovedBuffIDMap = {}
  local LuaIndex = 0
  for Index, BuffData in pairs(InBuffList) do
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

function c_UMG_Common_MonsterHealthWidget:UpdateBuffUI(BuffUIData)
  if self.IsFinishInit == false then
    return
  end
  if not BuffUIData or not BuffUIData.bBuffDisplayValid then
    if 0 ~= #self.BuffList then
      self:ResetBuffData()
      self.WidgetBP.List_Buff:BP_ResetItems(0)
    end
    return
  end
  local InBuffList = self:RebuildBuffList(BuffUIData.BuffDisplayList)
  local NewBuffNum = #InBuffList
  local OldBuffNum = #self.BuffList
  self.LastBuffNum = NewBuffNum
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

function c_UMG_Common_MonsterHealthWidget:OnRemoveBuffListEntry()
  if 0 ~= #self.BuffList then
    self.IsFinishInit = false
  end
  self.WidgetBP.List_Buff:BP_ResetItems(#self.BuffList)
end

function c_UMG_Common_MonsterHealthWidget:BindEvent_List_Buff_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  if not Index then
    _SP.Logger.LogWarn("c_UMG_Common_MonsterHealthWidget:BindEvent_List_Buff_BP_OnEntryInitialized Index is nil")
    return
  end
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_Common_MonsterHealthWidget:BindEvent_List_Buff_BP_OnEntryInitialized EntryController is nil")
    return
  end
  EntryController:InitWidget()
  local LuaIndex = Index + 1
  local BuffData = self.BuffList[LuaIndex]
  if BuffData then
    local BuffConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BuffUITable, BuffData.BuffID)
    if not BuffConfig then
      _SP.Logger.Log("c_UMG_Common_MonsterHealthWidget:InitBuffListEntry BuffConfig is nil, BuffID:" .. BuffData.BuffID)
      Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
      return
    end
    local Icon = self:GetLoadBuffIcon(BuffData.BuffID, BuffConfig.IconPath)
    EntryController:UpdateBuffChildData(BuffData, Icon, true)
  else
    _SP.Logger.LogWarn("c_UMG_Common_MonsterHealthWidget:InitBuffListEntry BuffData is nil")
  end
end

function c_UMG_Common_MonsterHealthWidget:BindEvent_List_Buff_BP_OnListInitFinished()
  local ListShowNum = self.WidgetBP.List_Buff:GetItemNumWithoutScroll()
  local ExtraNum = self.LastBuffNum - ListShowNum
  local Vis = ExtraNum > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.WidgetBP.Image_Ellipsis_1:SetVisibility(Vis)
  self.IsFinishInit = true
end

function c_UMG_Common_MonsterHealthWidget:UpdateBuffChildData(LuaIndex, NewBuffData)
  local Widget = self.WidgetBP.List_Buff:GetEntryWidgetFromItem(LuaIndex - 1)
  if Widget then
    local EntryController = self.ViewModel:GetWidgetLuaObjectByUserWidget(Widget)
    if EntryController then
      local OldBuffData = self.BuffList[LuaIndex]
      local IsSameBuff = OldBuffData and OldBuffData.BuffID == NewBuffData.BuffID
      local Icon
      if not IsSameBuff then
        local BuffConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BuffUITable, NewBuffData.BuffID)
        if BuffConfig then
          Icon = self:GetLoadBuffIcon(NewBuffData.BuffID, BuffConfig.IconPath)
        else
          _SP.Logger.LogWarn("c_UMG_Common_MonsterHealthWidget:UpdateBuffChildData BuffConfig is nil, BuffID:" .. NewBuffData.BuffID)
        end
      end
      EntryController:UpdateBuffChildData(NewBuffData, Icon, not IsSameBuff)
    else
      _SP.Logger.LogWarn("c_UMG_Common_MonsterHealthWidget:UpdateBuffChildData EntryController is nil")
    end
  end
end

function c_UMG_Common_MonsterHealthWidget:GetLoadBuffIcon(BuffID, BuffIconPath)
  if not BuffIconPath then
    _SP.Logger.Log("c_UMG_Common_MonsterHealthWidget:GetLoadBuffIcon BuffIconPath is nil, BuffID: " .. BuffID)
    return
  end
  local _BuffIcon = self.BuffIcon[BuffID]
  local Handle
  if not _BuffIcon then
    Handle, _BuffIcon = _SP.UIManager.UIItemBPManager:SyncLoadAsset(self.ControllerID, BuffIconPath)
    self.BuffIcon[BuffID] = _BuffIcon
    self.ItemImgHandle[#self.ItemImgHandle + 1] = Handle
    self.WidgetBP.TextureRefs:Add(_BuffIcon)
  end
  return _BuffIcon
end

function c_UMG_Common_MonsterHealthWidget:ResetElementData()
  self.ElementList = {}
  self.LastElementData = {}
  self.RemovedElementIDMap = {}
  self.IsFinishElement = nil
  self.NewElementDataMap = {}
  self.ElementCount = 0
end

function c_UMG_Common_MonsterHealthWidget:ReBuildElementDataNew(ElementTable)
  local ElementList = self.ElementList
  local ElementListCache = self.ElementListCache
  local LastElementDataMap = self.LastElementData
  local NewElementDataMap = self.NewElementDataMap
  local NewElementDataMapCache = self.NewElementDataMapCache
  local RemovedElementIDMap = self.RemovedElementIDMap
  local ElementIndexTable = self.ParentSubModule.SubModuleConfig.ElementIndexTable
  for ElementID in pairs(NewElementDataMap) do
    NewElementDataMap[ElementID] = nil
  end
  for Index in pairs(RemovedElementIDMap) do
    RemovedElementIDMap[Index] = nil
  end
  local LuaIndex = 0
  for _, InputElementData in pairs(ElementTable) do
    if InputElementData.CurrentLevel > 0 or InputElementData.CurrentPercentage > 0 then
      local ElementType = tonumber(InputElementData.SpecialStateType)
      local ElementID = ElementIndexTable[ElementType]
      if ElementID then
        LuaIndex = LuaIndex + 1
        local LastElementData = LastElementDataMap[ElementID]
        local OldElementData = ElementList[LuaIndex]
        local IsSameID = OldElementData and OldElementData.ElementID == ElementID
        local ElementData = ElementListCache[LuaIndex]
        if not ElementData then
          ElementData = {}
          ElementListCache[LuaIndex] = ElementData
        end
        ElementData.ElementID = ElementID
        ElementData.Percent = InputElementData.CurrentPercentage / 10000
        ElementData.LastPercent = LastElementData and LastElementData.Percent or 0
        ElementData.TimePercent = InputElementData.TriggeredEffectDurationPercentage or -1
        ElementData.LastTimePercent = LastElementData and LastElementData.TimePercent or 0
        ElementData.Level = InputElementData.TriggeredEffectLayerCount
        ElementData.LastLevel = LastElementData and LastElementData.Level or 0
        ElementData.IsNewElement = nil == LastElementData
        ElementData.IsSameID = IsSameID
        ElementList[LuaIndex] = ElementData
        local NewElementData = NewElementDataMapCache[ElementID]
        if not NewElementData then
          NewElementData = {}
          NewElementDataMapCache[ElementID] = NewElementData
        end
        NewElementData.Level = ElementData.Level
        NewElementData.Percent = ElementData.Percent
        NewElementData.TimePercent = ElementData.TimePercent
        NewElementData.Index = LuaIndex
        NewElementDataMap[ElementID] = NewElementData
      else
        _SP.Logger.Log("c_UMG_Common_MonsterHealthWidget:UpdateAbnormalState Index is nil, ElementType = %s", tostring(ElementType))
      end
    end
  end
  local OldElementCount = self.ElementCount
  for Index = LuaIndex + 1, OldElementCount do
    ElementList[Index] = nil
  end
  for ElementID, LastElementData in pairs(LastElementDataMap) do
    if not NewElementDataMap[ElementID] then
      RemovedElementIDMap[LastElementData.Index] = ElementID
    end
  end
  self.LastElementData = NewElementDataMap
  self.NewElementDataMap = LastElementDataMap
  self.ElementCount = LuaIndex
  return ElementList
end

function c_UMG_Common_MonsterHealthWidget:UpdateAbnormalState(AbnormalStateData)
  if not AbnormalStateData then
    if 0 ~= #self.ElementList then
      self:ResetElementData()
      self.WidgetBP.List_Element:BP_ResetItems(0)
    end
    return
  end
  if self.IsFinishElement == false then
    return
  end
  local NewElementList = self:ReBuildElementDataNew(AbnormalStateData.AbnormalStateInfo)
  local NewElementNum = #NewElementList
  local OldElementNum = #self.ElementList
  local EntryNum = self.WidgetBP.List_Element:GetEntryListNum()
  if NewElementNum ~= OldElementNum or EntryNum ~= NewElementNum then
    self.ElementList = NewElementList
    self.IsFinishElement = false
    local IsReSetItems = true
    for Index, ElementID in pairs(self.RemovedElementIDMap) do
      self.WidgetBP.List_Element:RemoveItemByAnim(Index - 1, "Common_Out", 0.25, 0)
      IsReSetItems = false
      _SP.Logger.Log("c_UMG_Common_MonsterHealthWidget, c_UMG_Common_Element:UpdateAbnormalState Remove Index = %s, ElementID = %s", tostring(Index), tostring(ElementID))
    end
    if IsReSetItems then
      self.WidgetBP.List_Element:BP_ResetItems(NewElementNum)
    end
  else
    for Index = 1, NewElementNum do
      self:UpdateElementWidget(Index, NewElementList[Index])
    end
    self.ElementList = NewElementList
  end
end

function c_UMG_Common_MonsterHealthWidget:BindEvent_List_Element_BP_OnEntryInitialized(Index, Widget, EntryControllerID)
  if not Index then
    _SP.Logger.LogWarn("c_UMG_Common_MonsterHealthWidget:BindEvent_List_Element_BP_OnEntryInitialized Index is nil")
    return
  end
  local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
  if not EntryController then
    _SP.Logger.LogWarn("c_UMG_Common_MonsterHealthWidget:BindEvent_List_Element_BP_OnEntryInitialized EntryController is nil")
    return
  end
  local LuaIndex = Index + 1
  self.ElementEntryControllerIDList[LuaIndex] = EntryControllerID
  EntryController:InitWidget()
  local ElementData = self.ElementList[LuaIndex]
  if ElementData then
    local IsUpdate = ElementData.IsNewElement or not ElementData.IsSameID
    EntryController:UpdateElementData(ElementData, IsUpdate)
  else
    _SP.Logger.LogWarn("c_UMG_Common_MonsterHealthWidget:BindEvent_List_Element_BP_OnEntryInitialized ElementData is nil")
  end
end

function c_UMG_Common_MonsterHealthWidget:OnRemoveElementListEntry()
  local ElementNum = #self.ElementList
  if 0 ~= ElementNum then
    self.IsFinishElement = false
  else
    self.IsFinishElement = true
  end
  _SP.Logger.Log("c_UMG_Common_MonsterHealthWidget c_UMG_Common_Element:OnRemoveElementListEntry num = " .. tostring(ElementNum))
  self.WidgetBP.List_Element:BP_ResetItems(#self.ElementList)
end

function c_UMG_Common_MonsterHealthWidget:BindEvent_List_Element_BP_OnListInitFinished()
  self.IsFinishElement = true
end

function c_UMG_Common_MonsterHealthWidget:UpdateElementWidget(LuaIndex, NewElementData)
  local EntryControllerID = self.ElementEntryControllerIDList[LuaIndex]
  if EntryControllerID then
    local EntryController = self.ViewModel:GetWidgetLuaObjectByID(EntryControllerID)
    if EntryController then
      EntryController:UpdateElementData(NewElementData, not NewElementData.IsSameID)
    else
      _SP.Logger.LogWarn("c_UMG_Common_MonsterHealthWidget:UpdateElementWidget EntryController is nil")
    end
  else
    _SP.Logger.LogWarn("c_UMG_Common_MonsterHealthWidget:UpdateElementWidget EntryControllerID is nil")
  end
end

function c_UMG_Common_MonsterHealthWidget:UpdateExecuteUI(ExecuteUIData)
end

function c_UMG_Common_MonsterHealthWidget:UpdateVisibility(bShowWidget)
  if self.bUpdatedVisible ~= nil and self.bUpdatedVisible == bShowWidget then
    return
  end
  self.bUpdatedVisible = bShowWidget
  if bShowWidget then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  elseif self.LastHealthPercent <= 0 then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_Out)
  else
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Common_MonsterHealthWidget:UpdateLockTarget(bHardLock)
  if self.IsHardLock ~= bHardLock then
    if bHardLock then
      self.WidgetBP:StopAnimation("Lock_Out")
      self.WidgetBP:PlayAnimation("Lock_In")
    else
      self.WidgetBP:StopAnimation("Lock_In")
      self.WidgetBP:PlayAnimation("Lock_Out")
    end
  end
  self.IsHardLock = bHardLock
end

function c_UMG_Common_MonsterHealthWidget:UpdateDefenseBar(DefenseBarData)
end

function c_UMG_Common_MonsterHealthWidget:OnFastCoreTick(DeltaTime)
  if not self.LastStunLock then
    self.AccStunUpdateTime = self.AccStunUpdateTime + DeltaTime
    if self.DelayStartUpdate == false and self.LastStunState == self.EStunState.UnStun and self.AccStunUpdateTime >= self.StunUpdateTime and self.DelayStartStunPencent ~= self.LastStunPercent then
      self.DelayEndStunPencent = self.LastStunPercent
      self.AccStunDelayUpdateTime = 0
      self.DelayStartUpdate = true
    end
    if self.DelayStartUpdate == true and self.DelayStartStunPencent ~= self.DelayEndStunPencent then
      self.AccStunDelayUpdateTime = self.AccStunDelayUpdateTime + DeltaTime
      local TempValue = self.AccStunDelayUpdateTime / self.StunDelayUpdateTime * (self.DelayEndStunPencent - self.DelayStartStunPencent) + self.DelayStartStunPencent
      if self.AccStunDelayUpdateTime >= self.StunDelayUpdateTime then
        TempValue = self.DelayEndStunPencent
        self.DelayStartStunPencent = self.DelayEndStunPencent
        self.DelayStartUpdate = false
      end
      self.WidgetBP.Pro_Normal:SetPercent(TempValue)
    end
  end
  self.AccHealthUpdateTime = self.AccHealthUpdateTime + DeltaTime
  if false == self.HealthDelayStartUpdate and (self.AccHealthUpdateTime >= self.HealthUpdateTime or self.IsDeath) and self.DelayStartHealthPencent ~= self.LastHealthPercent then
    self.DelayEndHealthPencent = self.LastHealthPercent
    self.AccHealthDelayUpdateTime = 0
    self.HealthDelayStartUpdate = true
  end
  if true == self.HealthDelayStartUpdate and self.DelayStartHealthPencent ~= self.DelayEndHealthPencent then
    self.AccHealthDelayUpdateTime = self.AccHealthDelayUpdateTime + DeltaTime
    local TempValue = self.AccHealthDelayUpdateTime / self.HealthDelayUpdateTime * (self.DelayEndHealthPencent - self.DelayStartHealthPencent) + self.DelayStartHealthPencent
    if self.AccHealthDelayUpdateTime >= self.HealthDelayUpdateTime then
      TempValue = self.DelayEndHealthPencent
      self.DelayStartHealthPencent = self.DelayEndHealthPencent
      self.HealthDelayStartUpdate = false
    end
    self.WidgetBP.ProgressBar_HealthReduceBar:SetPercent(TempValue)
  end
end

function c_UMG_Common_MonsterHealthWidget:LoadGuideWidget(GuideInfo)
  self.GuideInfo = GuideInfo
  local WidgetInfoList = {
    self.ParentSubModule.SubModuleConfig.GuideHighlightWidgetInfo,
    self.ParentSubModule.SubModuleConfig.GuideTextWidgetInfo
  }
  self.UILoadHandle = _SP.UIManager:RequestUILoadHandle(WidgetInfoList, self.ParentSubModule, "c_UMG_Common_MonsterHealthWidget")
  if not self.UILoadHandle then
    _SP.Logger.LogWarn("c_UMG_Common_MonsterHealthWidget:LoadGuideWidget - RequestUILoadHandle failed")
    return false
  end
  _SP.Logger.Log("c_UMG_Common_MonsterHealthWidget:LoadGuideWidget")
  self.UILoadHandle:BindWidgetCreatedEvent(self, self.OnGuideWidgetCreated)
  self.UILoadHandle:LoadWidget()
  self.UILoadHandle:CreateWidget()
end

function c_UMG_Common_MonsterHealthWidget:OnGuideWidgetCreated(ControllerIDList)
  self.WidgetBP.SizeBox_4:SetHeightOverride(self.GuideWidgetSizeBoxHeight)
  local ViewModel = self.ParentSubModule:GetViewModel()
  if not ViewModel then
    self:ReleaseUILoaderHandle()
    return
  end
  for Index = 1, #ControllerIDList do
    local ControllerId = ControllerIDList[Index]
    local Controller = ViewModel:GetWidgetLuaObjectByID(ControllerId)
    local Widget = ViewModel:GetWidgetBlueprintObjectByID(ControllerId)
    if Controller and Widget then
      if Controller.WidgetName == "UMG_GuideUI_HighlightBox_Combat" then
        local CanvasSlot = _SP.UIUtil.AddChildToPanel(self.WidgetBP.NamedSlot_Box, self.WidgetBP, self.ControllerID, Widget, nil, false, false)
        if CanvasSlot then
          local Anchor = UE.FAnchors()
          Anchor.Minimum = UE.FVector2D(0, 0)
          Anchor.Maximum = UE.FVector2D(1.0, 1.0)
          CanvasSlot:SetAlignment(UE.FVector2D(0, 0))
          CanvasSlot:SetOffsets(UE.FMargin(0, 0, 0, 0))
          CanvasSlot:SetAnchors(Anchor)
        end
      elseif Controller.WidgetName == "UMG_GuideUI_HighlightDesc_Combat" then
        local CanvasSlot = _SP.UIUtil.AddChildToPanel(self.WidgetBP.NamedSlot_Desc, self.WidgetBP, self.ControllerID, Widget, nil, false, false)
        if CanvasSlot then
          local Anchor = UE.FAnchors()
          Anchor.Minimum = UE.FVector2D(0.5, 0.5)
          Anchor.Maximum = UE.FVector2D(0.5, 0.5)
          CanvasSlot:SetAlignment(UE.FVector2D(0.5, 0.5))
          CanvasSlot:SetAnchors(Anchor)
          CanvasSlot:SetAutoSize(true)
        end
        Controller:ResetParamCustom()
        Controller:UpdateUIForHealthWidget(self.GuideInfo)
      end
    end
    self.ViewModel:OpenWidgetByID(ControllerId)
  end
end

function c_UMG_Common_MonsterHealthWidget:ReleaseUILoaderHandle()
  if self.UILoadHandle then
    self.UILoadHandle:ReleaseAll()
    self.UILoadHandle = nil
  end
end

return c_UMG_Common_MonsterHealthWidget
