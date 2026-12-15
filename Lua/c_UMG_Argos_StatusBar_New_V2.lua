local c_UMG_Argos_StatusBar_New_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Controller/c_UMG_Base_StatusBar_V2")
local EnergyBarControllerClassPath = "Module/CommonSubModule/SubModule_SkillUIMgr/EnergyBarController/It_EnergyBarController"
local EPS = 1.0E-4

function c_UMG_Argos_StatusBar_New_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_Dealy_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Argos_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Highlight01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Clip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Argos_glow_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Dealy_FillColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
  }
  self.Super.Super:OnInitialize()
  self.ArgosSkillUI = self:GetSubModuleSystem("Argos")
  self.WeaponIdInfo = self.ArgosSkillUI:GetWeaponIdInfo()
  self.CurBarPercent = 0
  self.IsStrengthen = false
  self.SkillThreshold = 0.166666
  self.Material = self.WidgetBP.Img_Highlight01:GetDynamicMaterial()
  self:InitDelayController()
  self:SetVMDefaultValue()
  self:RegisterEnergyBarController()
  self.EndTime = self.WidgetBP.Anim_Strengthen_Countdown_Empty:GetEndTime()
end

function c_UMG_Argos_StatusBar_New_V2:OnUnInitialize()
  self:UnInitDelayController()
  self.CurBarPercent = 0
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Argos_StatusBar_New_V2:OnShow()
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self:RefreshBindKeyState()
  self.ResetAll = true
  self.IsFull = false
  self.IsStrengthenEnding = false
  self.EnergyBarController:Start()
end

function c_UMG_Argos_StatusBar_New_V2:OnHidden()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  end
  self.EnergyBarController:Stop()
  self.CurBarPercent = 0
end

function c_UMG_Argos_StatusBar_New_V2:InitDelayController()
  local EnergyBar = self.WeaponIdInfo.EnergyBar
  local WeaponIndex, DepotID = EnergyBar.WeaponIndex, EnergyBar.DepotID
  local NeedDelayTime = self.WidgetBP.NeedDelayTime or 0.2
  local ChaseMultiplier = self.WidgetBP.ChaseMultiplier or 10
  local ClassPath = "Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Util/lt_StatusBarDelayV3"
  self.DelayController = _SP.MakeClass(ClassPath).New(WeaponIndex, DepotID, NeedDelayTime, ChaseMultiplier, 3)
end

function c_UMG_Argos_StatusBar_New_V2:UnInitDelayController()
  if self.DelayController then
    self.DelayController:OnDestruct()
  end
end

function c_UMG_Argos_StatusBar_New_V2:SetVMDefaultValue()
  self:SetWidgetLuaBindingValue("ProgressBar_Dealy_Percent", 0)
  self:SetWidgetLuaBindingValue("ProgressBar_Argos_Percent", 0)
  self:SetWidgetLuaBindingValue("Img_Highlight01_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("CanvasPanel_Clip_Visibility", UE.ESlateVisibility.Collapsed)
  self.CanvasSlot_BulletLight = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.Img_Bullet_Light_Add_Line)
end

function c_UMG_Argos_StatusBar_New_V2:UpdateEnergyInfoByTick(UpdateUIInfoParamTab, deltaTime)
  if not self.bIsShow then
    return
  end
  local BarPercent = 0
  if not (UpdateUIInfoParamTab[1] and UpdateUIInfoParamTab[2]) or 0 == UpdateUIInfoParamTab[2] then
    return
  end
  BarPercent = UpdateUIInfoParamTab[1] / UpdateUIInfoParamTab[2]
  self:ResetAllStates(BarPercent)
  self:SetMarkToPercent(self.SkillThreshold)
  self:StrengthenUpdate(UpdateUIInfoParamTab[3])
  self.DelayController:UpdatePercent(BarPercent, deltaTime)
  local DelayPercent = self.DelayController.DelayPercent
  local Percent = self.DelayController.CurPercent
  self.EnergyBarController:Update(deltaTime, Percent, self.CurPercent, DelayPercent)
  self.CurPercent = BarPercent
end

function c_UMG_Argos_StatusBar_New_V2:SetSkillThreshold(SkillThreshold)
  if SkillThreshold and self.SkillThreshold == SkillThreshold then
    return
  end
  self.SetMarkEnd = false
  self.SkillThreshold = SkillThreshold
  self:SetMarkToPercent(self.SkillThreshold)
end

function c_UMG_Argos_StatusBar_New_V2:RegisterEnergyBarController()
  self.EnergyBarController = _SP.MakeClass(EnergyBarControllerClassPath).New(self, "Argos_StatusBar")
  self.EnergyBarController:RegisterGroup("\232\131\189\233\135\143\230\157\161")
  self.EnergyBarController:SetGroupInitialState("\232\131\189\233\135\143\230\157\161", "\230\173\163\229\184\184")
  self.EnergyBarController:RegisterStates("\232\131\189\233\135\143\230\157\161", {
    {
      "\230\173\163\229\184\184",
      {
        OnEnter = self.OnEnergyNormalEnter
      }
    },
    {
      "\230\187\161",
      {
        OnEnter = self.OnEnergyFullEnter,
        OnExit = self.OnEnergyFullExit
      }
    },
    {
      "\232\131\189\233\135\143\229\135\143\229\176\145",
      {
        OnEnter = self.OnEnergyReductionEnter,
        OnUpdate = self.OnEnergyReductionUpdate
      }
    },
    {
      "\232\131\189\233\135\143\229\162\158\229\138\160",
      {
        OnEnter = self.OnEnergyIncreaseEnter,
        OnUpdate = self.OnEnergyIncreaseUpdate,
        OnExit = self.OnEnergyIncreaseExit
      }
    }
  })
  self.EnergyBarController:RegisterStateTransitions("\232\131\189\233\135\143\230\157\161", {
    {
      from = "\230\173\163\229\184\184",
      to = "\232\131\189\233\135\143\229\162\158\229\138\160",
      condition = self.IsEnergyIncrease
    },
    {
      from = "\230\173\163\229\184\184",
      to = "\232\131\189\233\135\143\229\135\143\229\176\145",
      condition = self.IsEnergyReduction
    },
    {
      from = "\230\173\163\229\184\184",
      to = "\230\187\161",
      condition = self.IsEnergyFull
    },
    {
      from = "\230\187\161",
      to = "\232\131\189\233\135\143\229\135\143\229\176\145",
      condition = self.IsFullEnergyReduction
    },
    {
      from = "\230\187\161",
      to = "\230\173\163\229\184\184",
      condition = self.IsEnergyEmpty
    },
    {
      from = "\232\131\189\233\135\143\229\135\143\229\176\145",
      to = "\230\173\163\229\184\184",
      condition = self.IsEnergyNormal
    },
    {
      from = "\232\131\189\233\135\143\229\135\143\229\176\145",
      to = "\232\131\189\233\135\143\229\162\158\229\138\160",
      condition = self.IsEnergyIncrease
    },
    {
      from = "\232\131\189\233\135\143\229\162\158\229\138\160",
      to = "\230\187\161",
      condition = self.IsEnergyFull
    },
    {
      from = "\232\131\189\233\135\143\229\162\158\229\138\160",
      to = "\230\173\163\229\184\184",
      condition = self.IsEnergyNormal
    },
    {
      from = "\232\131\189\233\135\143\229\162\158\229\138\160",
      to = "\232\131\189\233\135\143\229\135\143\229\176\145",
      condition = self.IsEnergyReduction
    }
  })
end

function c_UMG_Argos_StatusBar_New_V2:OnEnergyNormalEnter(FromState, Force, BarPercent, OldPercent, DelayPercent)
  if "\230\187\161" == FromState or "\232\131\189\233\135\143\229\162\158\229\138\160" == FromState and 0 == BarPercent then
    self:TryStopAminByNameList({
      "Anim_Energy_Strengthen_RecoveryAll",
      "Anim_Energy_RecoveryAll",
      "Anim_Energy_Switch",
      "Anim_Energy_Strengthen_Switch"
    })
    if "\230\187\161" == FromState then
      local AminName = self.IsStrengthen and "Anim_Energy_Strengthen_Empty" or "Anim_Energy_RecoveryAll_Empty"
      self.WidgetBP:PlayAnimation(self.WidgetBP[AminName])
    end
    if self.IsShowFlower then
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Flower_Empty)
      self.IsShowFlower = false
    end
    self:SetWidgetLuaBindingValue("ProgressBar_Dealy_Percent", BarPercent)
    self:SetWidgetLuaBindingValue("ProgressBar_Argos_Percent", BarPercent)
    self.DelayController.DelayPercent = BarPercent
    self.DelayController.CurPercent = BarPercent
  end
end

function c_UMG_Argos_StatusBar_New_V2:OnEnergyFullEnter(FromState, Force, BarPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_Dealy_Percent", BarPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_Argos_Percent", BarPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_Argos_glow_Percent", BarPercent)
  self:TryStopAminByNameList({
    "Anim_Energy_Strengthen_Empty",
    "Anim_Energy_RecoveryAll_Empty"
  })
  local AminName = self.IsStrengthen and "Anim_Energy_Strengthen_RecoveryAll" or "Anim_Energy_RecoveryAll"
  self.WidgetBP:PlayAnimation(self.WidgetBP[AminName])
end

function c_UMG_Argos_StatusBar_New_V2:OnEnergyFullExit()
  self:TryStopAminByNameList({
    "Anim_Energy_Strengthen_RecoveryAll",
    "Anim_Energy_RecoveryAll"
  })
end

function c_UMG_Argos_StatusBar_New_V2:TryStopAminByNameList(AnimNameTab)
  for _, animName in pairs(AnimNameTab) do
    local isPlaying = self.WidgetBP:IsAnimationPlaying(self.WidgetBP[animName])
    if isPlaying then
      self.WidgetBP:StopAnimation(self.WidgetBP[animName])
    end
  end
end

function c_UMG_Argos_StatusBar_New_V2:ResetAllStates(InPercent, InEndTime)
  if not self.ResetAll or not InPercent then
    return
  end
  _SP.Logger.Log("c_UMG_Argos_StatusBar_New_V2:\229\188\186\229\136\182\229\136\183\230\150\176\231\138\182\230\128\129 InPercent " .. InPercent)
  self.ResetAll = false
  self:TryStopAminByNameList({
    "Anim_Energy_Switch",
    "Anim_Energy_RecoveryAll",
    "Anim_Energy_RecoveryAll_Empty",
    "Anim_Energy_Strengthen",
    "Anim_Energy_Strengthen_Switch",
    "Anim_Energy_Strengthen_RecoveryAll",
    "Anim_Energy_Strengthen_Empty",
    "Anim_Strengthen_Countdown_Loop",
    "Anim_Strengthen_Countdown_Empty",
    "Anim_Flower_Empty"
  })
  self:SetWidgetLuaBindingValue("ProgressBar_Dealy_Percent", InPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_Argos_glow_Percent", InPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_Argos_Percent", InPercent)
  if 1 == InPercent then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_RecoveryAll)
  end
  if InPercent >= self.SkillThreshold then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Switch, self.WidgetBP.Anim_Energy_Switch:GetEndTime() - 0.02)
    self.IsShowFlower = true
  end
  if not InEndTime or InEndTime <= 0 then
    if self.IsStrengthen then
      self:StrengthenExit()
    else
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Strengthen_Reset)
    end
  end
end

function c_UMG_Argos_StatusBar_New_V2:StrengthenEnter(InEndTime)
  if not InEndTime or self.IsStrengthen or InEndTime <= 0 then
    return
  end
  if self.IsStrengthenEnding and InEndTime <= self.EndTime then
    return
  end
  self.IsStrengthen = true
  self.IsStrengthenEnding = false
  _SP.Logger.Log("c_UMG_Argos_StatusBar_New_V2:\232\191\155\229\133\165\229\188\186\229\140\150 \229\137\169\228\189\153\230\151\182\233\151\180", InEndTime)
  if InEndTime >= 2 then
    self:TryStopAminByNameList({
      "Anim_Strengthen_Countdown_Loop",
      "Anim_Strengthen_Countdown_Empty"
    })
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Strengthen)
    if self.FloatCompare(InEndTime, 9.5) >= 0 then
      self:TryStopAminByNameList({
        "Anim_Flower_Empty"
      })
      self.IsShowFlower = true
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Switch)
      self:SetWidgetLuaBindingValue("ProgressBar_Dealy_Percent", 1)
      self:SetWidgetLuaBindingValue("ProgressBar_Argos_Percent", 1)
      self.DelayController.DelayPercent = 1
      self.DelayController.CurPercent = 1
    end
  else
    self:StrengthenCountdownEnter()
  end
end

function c_UMG_Argos_StatusBar_New_V2:StrengthenUpdate(InEndTime)
  self:StrengthenEnter(InEndTime)
  if not self.IsStrengthen then
    return
  end
  if InEndTime > 0 and InEndTime <= 2 and not self.IsCountdown then
    self:StrengthenCountdownEnter(InEndTime)
  elseif InEndTime <= self.EndTime then
    self:StrengthenExit(InEndTime)
  end
end

function c_UMG_Argos_StatusBar_New_V2:StrengthenCountdownEnter(InEndTime)
  if self.IsCountdown then
    return
  end
  _SP.Logger.Log("c_UMG_Argos_StatusBar_New_V2:\232\191\155\229\133\165\229\188\186\229\140\150\229\128\146\232\174\161\230\151\182 \229\137\169\228\189\153\230\151\182\233\151\180", InEndTime)
  self:TryStopAminByNameList({
    "Anim_Energy_Strengthen",
    "Anim_Strengthen_Countdown_Empty"
  })
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Strengthen_Countdown_Loop, 0, 0, 0)
  self.IsCountdown = true
end

function c_UMG_Argos_StatusBar_New_V2:StrengthenExit(InEndTime)
  if not self.IsStrengthen or self.IsStrengthenEnding then
    return
  end
  _SP.Logger.Log("c_UMG_Argos_StatusBar_New_V2:\229\188\186\229\140\150\231\187\147\230\157\159 \229\137\169\228\189\153\230\151\182\233\151\180", InEndTime)
  self:TryStopAminByNameList({
    "Anim_Energy_Strengthen",
    "Anim_Strengthen_Countdown_Loop"
  })
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Strengthen_Countdown_Empty)
  self.IsStrengthenEnding = true
  self.IsCountdown = false
  self.IsStrengthen = false
end

function c_UMG_Argos_StatusBar_New_V2:OnEnergyIncreaseEnter(FromState, Force, BarPercent, OldPercent, DelayPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_Dealy_FillColorAndOpacity", self.WidgetBP.LC_EnergyDelay_Increase)
  self.LastDelayPercent = DelayPercent
  self:OnEnergyIncreaseUpdate(0, BarPercent, OldPercent, DelayPercent)
  self:SetWidgetLuaBindingValue("CanvasPanel_Clip_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Img_Highlight01_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Argos_StatusBar_New_V2:OnEnergyIncreaseUpdate(dt, BarPercent, OldPercent, DelayPercent)
  if not (BarPercent and OldPercent) or not DelayPercent then
    return
  end
  if 1 == BarPercent then
    self.IsFull = true
  end
  local thr = self.SkillThreshold
  if nil == thr or nil == DelayPercent then
    return
  end
  local prevDelay = self.LastDelayPercent or DelayPercent
  local reachedThr = DelayPercent >= thr - EPS
  local prevReachedThr = prevDelay >= thr - EPS
  if not (not reachedThr or prevReachedThr) or not self.IsShowFlower and reachedThr then
    self:TryStopAminByNameList({
      "Anim_Flower_Empty"
    })
    self.IsShowFlower = true
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Switch)
  end
  self.LastDelayPercent = DelayPercent
  self:SetWidgetLuaBindingValue("ProgressBar_Dealy_Percent", BarPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_Argos_glow_Percent", BarPercent)
  if self.Material then
    self.Material:SetScalarParameterValue("Percent", BarPercent)
  end
  self:SetBulletLightToPercent(DelayPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_Argos_Percent", DelayPercent)
end

function c_UMG_Argos_StatusBar_New_V2:OnEnergyIncreaseExit(BarPercent, OldPercent, DelayPercent)
  self:SetWidgetLuaBindingValue("CanvasPanel_Clip_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Img_Highlight01_Visibility", UE.ESlateVisibility.Collapsed)
  self.IsFull = false
end

function c_UMG_Argos_StatusBar_New_V2:OnEnergyReductionEnter(FromState, Force, BarPercent, OldPercent, DelayPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_Dealy_FillColorAndOpacity", self.WidgetBP.LC_EnergyDelay_Reduction)
  self:TryShowFlowerByBarPercent(BarPercent)
  self:SetWidgetLuaBindingValue("CanvasPanel_Clip_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Img_Highlight01_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Argos_StatusBar_New_V2:OnEnergyReductionUpdate(dt, BarPercent, OldPercent, DelayPercent)
  if not (BarPercent and OldPercent) or not DelayPercent then
    return
  end
  if self.IsShowFlower and BarPercent < self.SkillThreshold and OldPercent >= self.SkillThreshold then
    self:TryStopAminByNameList({
      "Anim_Energy_Switch",
      "Anim_Energy_Strengthen_Switch"
    })
    self.IsShowFlower = false
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Flower_Empty)
  end
  self:TryShowFlowerByBarPercent(BarPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_Argos_Percent", BarPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_Argos_glow_Percent", BarPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_Dealy_Percent", DelayPercent)
end

function c_UMG_Argos_StatusBar_New_V2:IsEnergyFull(CurPercent, OldPercent, DelayPercent)
  return 1 == CurPercent and 1 == DelayPercent
end

function c_UMG_Argos_StatusBar_New_V2:IsEnergyNormal(CurPercent, OldPercent, DelayPercent)
  return (CurPercent == DelayPercent or self.IsFull and 0 == CurPercent) and 1 ~= CurPercent
end

function c_UMG_Argos_StatusBar_New_V2:IsEnergyIncrease(CurPercent, OldPercent, DelayPercent)
  return DelayPercent < CurPercent
end

function c_UMG_Argos_StatusBar_New_V2:IsEnergyReduction(CurPercent, OldPercent, DelayPercent)
  return CurPercent < DelayPercent and not self.IsFull
end

function c_UMG_Argos_StatusBar_New_V2:IsFullEnergyReduction(CurPercent, OldPercent, DelayPercent)
  return OldPercent < CurPercent and 0 ~= CurPercent
end

function c_UMG_Argos_StatusBar_New_V2:IsEnergyEmpty(CurPercent, OldPercent, DelayPercent)
  return 0 == CurPercent
end

function c_UMG_Argos_StatusBar_New_V2:IsCrossSkillThreshold(barPercent, prevBarPercent)
  if not self.SkillThreshold or 0 == self.SkillThreshold or not prevBarPercent then
    return false
  end
  if barPercent >= self.SkillThreshold and prevBarPercent < self.SkillThreshold then
    return true
  end
  if barPercent < self.SkillThreshold and prevBarPercent >= self.SkillThreshold then
    return true
  end
  return false
end

function c_UMG_Argos_StatusBar_New_V2:TryShowFlowerByBarPercent(BarPercent)
  local thr = self.SkillThreshold
  if nil == thr or nil == BarPercent then
    return
  end
  local reachedThr = BarPercent >= thr - EPS
  if reachedThr and not self.IsShowFlower then
    self:TryStopAminByNameList({
      "Anim_Flower_Empty"
    })
    self.IsShowFlower = true
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Switch)
  end
  if not reachedThr and self.IsShowFlower then
    self:TryStopAminByNameList({
      "Anim_Energy_Switch",
      "Anim_Energy_Strengthen_Switch"
    })
    self.IsShowFlower = false
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Flower_Empty)
  end
end

function c_UMG_Argos_StatusBar_New_V2:SetBulletLightToPercent(InPercent)
  local Ret, ScreenStartPos, ScreenEndPos = UE.UUWidgetExtensionHelper.GetUserWidgetShowInScreen(self.WidgetBP.CanvasPanel_Clip)
  if not Ret then
    return
  end
  local Pos = (ScreenEndPos - ScreenStartPos) * InPercent
  if self.CanvasSlot_BulletLight then
    self.CanvasSlot_BulletLight:SetPosition(UE.FVector2D(math.abs(Pos.x), 0))
  end
end

function c_UMG_Argos_StatusBar_New_V2:SetMarkToPercent(InPercent)
  if self.SetMarkEnd or not self.SkillThreshold then
    return
  end
  local Ret, ScreenStartPos, ScreenEndPos = UE.UUWidgetExtensionHelper.GetUserWidgetShowInScreen(self.WidgetBP.CanvasPanel_Mark)
  if not Ret then
    return
  end
  local Pos = (ScreenEndPos - ScreenStartPos) * InPercent
  if 0 ~= Pos.x then
    _SP.Logger.Log("c_UMG_Argos_StatusBar_New_V2:\230\138\128\232\131\189\233\152\136\229\128\188\230\155\180\230\150\176\229\174\140\230\136\144 " .. InPercent)
    local CanvasSlot_Mark = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.CP_Mark)
    if CanvasSlot_Mark then
      CanvasSlot_Mark:SetPosition(UE.FVector2D(math.abs(Pos.x), 0))
    end
    self.SetMarkEnd = true
  end
end

function c_UMG_Argos_StatusBar_New_V2.FloatCompare(a, b, eps)
  if nil == a or nil == b then
    return 0
  end
  eps = eps or EPS
  local diff = a - b
  if eps < diff then
    return 1
  end
  if diff < -eps then
    return -1
  end
  return 0
end

return c_UMG_Argos_StatusBar_New_V2
