local c_UMG_Grimm_StatusBar_New_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Controller/c_UMG_Base_StatusBar_V2")
local EnergyBarControllerClassPath = "Module/CommonSubModule/SubModule_SkillUIMgr/EnergyBarController/It_EnergyBarController"
local EnergyThreshold = 0.5
local MaxEBatteryNum = 3
local EPS = 1.0E-4
local DelayThreshold = 0.02

function c_UMG_Grimm_StatusBar_New_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_Delay_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Normal_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Fx_Img_Highlight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  local NeedDelayTime = self.WidgetBP.NeedDelayTime or 0.2
  local ChaseMultiplier = self.WidgetBP.ChaseMultiplier or 10
  self.DelayController = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Util/lt_StatusBarDelayV3").New(0, 10054001, NeedDelayTime, ChaseMultiplier, 1)
  self.Super.Super:OnInitialize()
  self:RegisterEnergyBarController()
end

function c_UMG_Grimm_StatusBar_New_V2:OnUnInitialize()
  if self.DelayController then
    self.DelayController:OnDestruct()
  end
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Grimm_StatusBar_New_V2:OnShow()
  self:ResetData()
  self:BindInputEvent()
  self:SetKeyTipsShow(true)
  self.EnergyBarController:Start()
end

function c_UMG_Grimm_StatusBar_New_V2:OnHidden()
  self:UnbindInputEvent()
  self.EnergyBarController:Stop()
  self.WidgetBP:StopAllAnimations()
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Reset)
end

function c_UMG_Grimm_StatusBar_New_V2:BindInputEvent()
  self:UnbindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if not InputSys then
    return
  end
  self.LK_Key_E_Handle.Pressed = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_E, UE.ESPInputTriggerType.Pressed, self, self.PlayersPressedSkills)
end

function c_UMG_Grimm_StatusBar_New_V2:UnbindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys and self.LK_Key_E_Handle then
    for k, v in pairs(self.LK_Key_E_Handle) do
      InputSys:UnBindLogicKeyEvent(v)
    end
  end
  self.LK_Key_E_Handle = {}
end

function c_UMG_Grimm_StatusBar_New_V2:ResetData()
  self.ResetAllState = true
  self.Material = self.WidgetBP.Fx_Img_Highlight:GetDynamicMaterial()
  self.CanvasSlot_Light = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.Img_ProgressBar_Light_Add_Line)
  self:SetWidgetLuaBindingValue("Fx_Img_Highlight_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Grimm_StatusBar_New_V2:UpdateEnergyInfoByTick(WeaponInfo, dt)
  if not self.bIsShow then
    return
  end
  self:ResetAllStates(WeaponInfo)
  self.DelayController:UpdatePercent(WeaponInfo.EnergyBar.Per, dt)
  local DelayPercent = self.DelayController.DelayPercent
  local CurPercent = self.DelayController.CurPercent
  self:TryPlayBatteryAminByNum(WeaponInfo.Skill.Per)
  self.EnergyBarController:Update(dt, CurPercent, DelayPercent, WeaponInfo)
  self.PrevDelayPercent = DelayPercent
  self.WeaponInfo = WeaponInfo
end

function c_UMG_Grimm_StatusBar_New_V2:ResetAllStates(WeaponInfo)
  if not self.ResetAllState then
    return
  end
  self.ResetAllState = false
  self.WidgetBP:StopAllAnimations()
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Reset)
  if WeaponInfo.EnergyBar.Per >= 0.5 then
    self:PlayAnimationLastFrame(self.WidgetBP, "Anim_Energy_RecoveryAll_Half_Left")
    if 1 == WeaponInfo.EnergyBar.Per then
      self:PlayAnimationLastFrame(self.WidgetBP, "Anim_Energy_RecoveryAll_Half_Right")
    end
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Switch_Reset)
  else
    self:PlayAnimationLastFrame(self.WidgetBP, "Anim_Switch")
  end
  local Num = math.floor((WeaponInfo.Skill.Per + EPS) * MaxEBatteryNum)
  self.LastBatteryNum = Num
  for i = 1, MaxEBatteryNum do
    local Widget = self.WidgetBP.UMG_Grimm_BulletList["UMG_Grimm_Bullet0" .. math.floor(i)]
    if i <= Num then
      self:PlayAnimationLastFrame(Widget, "Bullet_Highlight")
    else
      self:PlayAnimationLastFrame(Widget, "Bullet_Empty")
    end
  end
  if Num == MaxEBatteryNum then
    self:PlayAnimationLastFrame(self.WidgetBP, "Anim_Energy_Full")
  end
end

function c_UMG_Grimm_StatusBar_New_V2:RegisterEnergyBarController()
  self.EnergyBarController = _SP.MakeClass(EnergyBarControllerClassPath).New(self, "Grimm_StatusBar")
  self.EnergyBarController:RegisterGroup("\232\131\189\233\135\143\230\157\161")
  self.EnergyBarController:SetGroupInitialState("\232\131\189\233\135\143\230\157\161", "\230\153\174\233\128\154")
  self.EnergyBarController:RegisterStates("\232\131\189\233\135\143\230\157\161", {
    {
      "\230\153\174\233\128\154",
      {
        OnUpdate = self.OnEnergyNormalUpdate
      }
    },
    {
      "\232\131\189\233\135\143\229\162\158\233\149\191",
      {
        OnEnter = self.OnEnergyIncreaseEnter,
        OnUpdate = self.OnEnergyIncreaseUpdate,
        OnExit = self.OnEnergyIncreaseExit
      }
    },
    {
      "\229\162\158\229\138\160\231\187\143\232\191\135\233\152\136\229\128\188",
      {
        transient = true,
        OnEnter = self.OnEnergyAddToThresholdEnter
      }
    },
    {
      "\229\135\143\229\176\145\231\187\143\232\191\135\233\152\136\229\128\188",
      {
        transient = true,
        OnEnter = self.OnEnergySubToThresholdEnter
      }
    },
    {
      "\230\187\161",
      {
        OnEnter = self.OnEnergyFullEnter,
        OnExit = self.OnEnergyFullExit
      }
    }
  })
  self.EnergyBarController:RegisterStateTransitions("\232\131\189\233\135\143\230\157\161", {
    {
      from = "\230\187\161",
      to = "\230\153\174\233\128\154",
      condition = self.IsEnergyNormal
    },
    {
      from = "\230\153\174\233\128\154",
      to = "\229\162\158\229\138\160\231\187\143\232\191\135\233\152\136\229\128\188",
      condition = self.IsAddToEnergyThreshold
    },
    {
      from = "\230\153\174\233\128\154",
      to = "\229\135\143\229\176\145\231\187\143\232\191\135\233\152\136\229\128\188",
      condition = self.IsSubToEnergyThreshold
    },
    {
      from = "\230\153\174\233\128\154",
      to = "\232\131\189\233\135\143\229\162\158\233\149\191",
      condition = self.IsEnergyIncrease
    },
    {
      from = "\230\153\174\233\128\154",
      to = "\230\187\161",
      condition = self.IsEnergyFull
    },
    {
      from = "\232\131\189\233\135\143\229\162\158\233\149\191",
      to = "\229\162\158\229\138\160\231\187\143\232\191\135\233\152\136\229\128\188",
      condition = self.IsAddToEnergyThreshold
    },
    {
      from = "\232\131\189\233\135\143\229\162\158\233\149\191",
      to = "\229\135\143\229\176\145\231\187\143\232\191\135\233\152\136\229\128\188",
      condition = self.IsSubToEnergyThreshold
    },
    {
      from = "\232\131\189\233\135\143\229\162\158\233\149\191",
      to = "\230\187\161",
      condition = self.IsEnergyFull
    },
    {
      from = "\232\131\189\233\135\143\229\162\158\233\149\191",
      to = "\230\153\174\233\128\154",
      condition = self.IsEnergyNormal
    },
    {
      from = "\229\162\158\229\138\160\231\187\143\232\191\135\233\152\136\229\128\188",
      to = "\232\131\189\233\135\143\229\162\158\233\149\191",
      condition = self.IsEnergyIncrease
    },
    {
      from = "\229\162\158\229\138\160\231\187\143\232\191\135\233\152\136\229\128\188",
      to = "\230\187\161",
      condition = self.IsEnergyFull
    },
    {
      from = "\229\162\158\229\138\160\231\187\143\232\191\135\233\152\136\229\128\188",
      to = "\230\153\174\233\128\154",
      condition = self.IsEnergyNormal
    },
    {
      from = "\229\135\143\229\176\145\231\187\143\232\191\135\233\152\136\229\128\188",
      to = "\230\153\174\233\128\154",
      condition = self.IsEnergyNormal
    }
  })
end

function c_UMG_Grimm_StatusBar_New_V2:TryPlayBatteryAminByNum(InPercent)
  local Num = math.floor((InPercent + EPS) * MaxEBatteryNum)
  self.LastBatteryNum = self.LastBatteryNum or 0
  if Num ~= self.LastBatteryNum then
    if Num > self.LastBatteryNum then
      for i = self.LastBatteryNum + 1, Num do
        local Widget = self.WidgetBP.UMG_Grimm_BulletList["UMG_Grimm_Bullet0" .. math.floor(i)]
        if Widget then
          Widget:StopAnimation(Widget.Bullet_Empty)
          Widget:PlayAnimation(Widget.Bullet_Highlight)
        end
      end
      if Num == MaxEBatteryNum then
        self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_Full_Empty)
        self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Full)
      end
    else
      for i = Num + 1, self.LastBatteryNum do
        local Widget = self.WidgetBP.UMG_Grimm_BulletList["UMG_Grimm_Bullet0" .. math.floor(i)]
        if Widget then
          Widget:StopAnimation(Widget.Bullet_Highlight)
          Widget:PlayAnimation(Widget.Bullet_Empty)
        end
      end
      if self.LastBatteryNum == MaxEBatteryNum and Num ~= MaxEBatteryNum then
        self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Energy_Full)
        self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Full_Empty)
      end
    end
    self.LastBatteryNum = Num
  end
end

function c_UMG_Grimm_StatusBar_New_V2:OnEnergyNormalUpdate(dt, CurPercent, DelayPercent, WeaponInfo)
  self:SetWidgetLuaBindingValue("ProgressBar_Delay_Percent", CurPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_Normal_Percent", CurPercent)
end

function c_UMG_Grimm_StatusBar_New_V2:OnEnergyIncreaseEnter(FromState, Force, CurPercent, DelayPercent, WeaponInfo)
  self:OnEnergyIncreaseUpdate(0, CurPercent, DelayPercent, WeaponInfo)
  self:SetWidgetLuaBindingValue("Fx_Img_Highlight_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Grimm_StatusBar_New_V2:OnEnergyIncreaseUpdate(dt, CurPercent, DelayPercent, WeaponInfo)
  self:SetWidgetLuaBindingValue("ProgressBar_Normal_Percent", DelayPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_Delay_Percent", CurPercent)
  if self.Material then
    self.Material:SetScalarParameterValue("Percent", CurPercent)
  end
end

function c_UMG_Grimm_StatusBar_New_V2:OnEnergyIncreaseExit(CurPercent, DelayPercent, WeaponInfo)
  self:OnEnergyIncreaseUpdate(0, CurPercent, DelayPercent, WeaponInfo)
  self:SetWidgetLuaBindingValue("Fx_Img_Highlight_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Grimm_StatusBar_New_V2:OnEnergyAddToThresholdEnter(FromState, Force, CurPercent, DelayPercent, WeaponInfo)
  self:TryStopAminByNameList({
    "Anim_Energy_Left_Empty"
  })
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Switch, 0, 1, 1)
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_RecoveryAll_Half_Left)
end

function c_UMG_Grimm_StatusBar_New_V2:OnEnergySubToThresholdEnter(FromState, Force, CurPercent, DelayPercent, WeaponInfo)
  self.CachePer = self.WeaponInfo.EnergyBar.Per
  self:TryStopAminByNameList({
    "Anim_Energy_RecoveryAll_Half_Left"
  })
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Switch)
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Left_Empty)
end

function c_UMG_Grimm_StatusBar_New_V2:OnEnergyFullEnter(FromState, Force, CurPercent, DelayPercent, WeaponInfo)
  self:SetWidgetLuaBindingValue("ProgressBar_Normal_Percent", DelayPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_Delay_Percent", CurPercent)
  self:TryStopAminByNameList({
    "Anim_Energy_Right_Empty"
  })
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_RecoveryAll_Half_Right)
end

function c_UMG_Grimm_StatusBar_New_V2:OnEnergyFullExit(CurPercent, DelayPercent, WeaponInfo)
  self:TryStopAminByNameList({
    "Anim_Energy_RecoveryAll_Half_Right"
  })
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Right_Empty)
end

function c_UMG_Grimm_StatusBar_New_V2:IsEnergyNormal(CurPercent, DelayPercent, WeaponInfo)
  return 1 ~= CurPercent and 0 == self.FloatCompare(CurPercent, DelayPercent, DelayThreshold)
end

function c_UMG_Grimm_StatusBar_New_V2:IsEnergyFull(CurPercent, DelayPercent, WeaponInfo)
  return CurPercent == DelayPercent and 1 == CurPercent
end

function c_UMG_Grimm_StatusBar_New_V2:IsEnergyIncrease(CurPercent, DelayPercent, WeaponInfo)
  return self.FloatCompare(CurPercent, DelayPercent, DelayThreshold) > 0
end

function c_UMG_Grimm_StatusBar_New_V2:IsAddToEnergyThreshold(CurPercent, DelayPercent, WeaponInfo)
  if self.PrevDelayPercent == nil then
    return false
  end
  return self.FloatCompare(self.PrevDelayPercent, EnergyThreshold) <= 0 and self.FloatCompare(DelayPercent, EnergyThreshold) > 0
end

function c_UMG_Grimm_StatusBar_New_V2:IsSubToEnergyThreshold(CurPercent, DelayPercent, WeaponInfo)
  if self.PrevDelayPercent == nil then
    return false
  end
  return self.FloatCompare(self.PrevDelayPercent, EnergyThreshold) >= 0 and self.FloatCompare(CurPercent, EnergyThreshold) < 0
end

function c_UMG_Grimm_StatusBar_New_V2:PlayersPressedSkills()
  if not self:IsCanUseSkill() then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Empty)
  end
  self.CachePer = nil
end

function c_UMG_Grimm_StatusBar_New_V2:IsCanUseSkill()
  if not self.WeaponInfo or not self.WeaponInfo.EnergyBar then
    return false
  end
  local CachePer = self.CachePer or self.WeaponInfo.EnergyBar.Per or 0
  return CachePer >= 0.5
end

function c_UMG_Grimm_StatusBar_New_V2.FloatCompare(a, b, eps)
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

function c_UMG_Grimm_StatusBar_New_V2:PlayAnimationLastFrame(WidgetBP, AnimationName)
  local anim = AnimationName and WidgetBP and WidgetBP[AnimationName]
  if not anim then
    _SP.Logger.LogError("c_UMG_Grimm_StatusBar_New_V2:PlayAnimationLastFrame \229\138\168\231\148\187\228\184\141\229\173\152\229\156\168: " .. tostring(AnimationName))
    return false
  end
  WidgetBP:PlayAnimation(anim, math.max(anim:GetEndTime() - 0.02, 0))
end

function c_UMG_Grimm_StatusBar_New_V2:TryStopAminByNameList(AnimNameTab)
  for _, animName in pairs(AnimNameTab) do
    local isPlaying = self.WidgetBP:IsAnimationPlaying(self.WidgetBP[animName])
    if isPlaying then
      self.WidgetBP:StopAnimation(self.WidgetBP[animName])
    end
  end
end

return c_UMG_Grimm_StatusBar_New_V2
