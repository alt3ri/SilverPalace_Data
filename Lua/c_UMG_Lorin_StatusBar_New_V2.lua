local c_UMG_Lorin_StatusBar_New_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_CharactorSkillsUI/SM_SkillsUIBase/Controller/c_UMG_Base_StatusBar")
local EnergyBarControllerClassPath = "Module/CommonSubModule/SubModule_SkillUIMgr/EnergyBarController/It_EnergyBarController"
local MaxEnergyBeanNum = 2
local HoldTime = 0.2
local EPS = 1.0E-4

function c_UMG_Lorin_StatusBar_New_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_Lorin_Delay_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Lorin_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Fx_Img_Highlight01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Fx_Img_Highlight02_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.Super.Super:OnInitialize()
  local NeedDelayTime = self.WidgetBP.NeedDelayTime or 0.2
  local ChaseMultiplier = self.WidgetBP.ChaseMultiplier or 10
  self.DelayController = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Util/lt_StatusBarDelayV3").New(0, 10062002, NeedDelayTime, ChaseMultiplier, 1)
  self:RegisterEnergyBarController()
  self.HightLineMaterial1 = self.WidgetBP.Fx_Img_Highlight01:GetDynamicMaterial()
  self.HightLineMaterial2 = self.WidgetBP.Fx_Img_Highlight02:GetDynamicMaterial()
  self.EnergyBeans = 0
end

function c_UMG_Lorin_StatusBar_New_V2:OnUnInitialize()
  if self.EnergyBarController then
    self.EnergyBarController:Destroy()
    self.EnergyBarController = nil
  end
  if self.DelayController then
    self.DelayController:OnDestruct()
    self.DelayController = nil
  end
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Lorin_StatusBar_New_V2:OnShow()
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.RefreshBindKeyState)
  self.WidgetBP.CanvasPanel_Highlight:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Fx_Img_Highlight01_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Fx_Img_Highlight02_Visibility", UE.ESlateVisibility.Collapsed)
  self.IsFull = false
  self.ResetAllState = true
  self.HoldStart = false
  self.EnergyBeans = 0
  self.EnergyBarController:Start()
  self:BindInputEvent()
end

function c_UMG_Lorin_StatusBar_New_V2:OnHidden()
  if self.OnDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
    self.OnDeviceChangedHandle = nil
  end
  self.HoldStart = false
  self.IgnoreOnceSkillHold = false
  self.EnergyBarController:Stop()
  self.WidgetBP:StopAllAnimations()
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Reset)
  self:UnbindInputEvent()
end

function c_UMG_Lorin_StatusBar_New_V2:BindInputEvent()
  self:UnbindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if not InputSys then
    return
  end
  self.LK_Key_E_Handle.Pressed = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_E, UE.ESPInputTriggerType.Pressed, self, self.PlayersPressedSkills)
  self.LK_Key_E_Handle.Released = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_E, UE.ESPInputTriggerType.Released, self, self.PlayersReleaseSkills)
end

function c_UMG_Lorin_StatusBar_New_V2:UnbindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys and self.LK_Key_E_Handle then
    for k, v in pairs(self.LK_Key_E_Handle) do
      InputSys:UnBindLogicKeyEvent(v)
    end
  end
  self.LK_Key_E_Handle = {}
end

function c_UMG_Lorin_StatusBar_New_V2:UpdateEnergyInfoByTick(WeaponInfo, dt)
  if not self.bIsShow then
    return
  end
  self:UpdateHoldTime(dt)
  self.DelayController:UpdatePercent(WeaponInfo.EnergyBar.Per, dt)
  self:ResetAllStates(WeaponInfo)
  local DelayPercent = self.DelayController.DelayPercent
  local CurPercent = self.DelayController.CurPercent
  self:TryPlayEnergyBeanAminByNum(WeaponInfo.UltSkill)
  self.EnergyBarController:Update(dt, CurPercent, DelayPercent, WeaponInfo)
  self:SetWidgetLuaBindingValue("ProgressBar_Lorin_Delay_Percent", CurPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_Lorin_Percent", DelayPercent)
  self.WeaponInfo = WeaponInfo
end

function c_UMG_Lorin_StatusBar_New_V2:ResetAllStates(WeaponInfo)
  if not self.ResetAllState then
    return
  end
  self.ResetAllState = false
  self.IsFull = 1 == WeaponInfo.EnergyBar.Per
  self.WidgetBP:StopAllAnimations()
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Reset)
  self.EnergyBeans = math.floor((WeaponInfo.UltSkill.Per + EPS) * MaxEnergyBeanNum)
  for i = 1, self.EnergyBeans do
    self.WidgetBP:PlayAnimation(self.WidgetBP["Anim_Bean0" .. tostring(i) .. "_Always"])
  end
  if self.IsFull then
    self:PlayAnimationLastFrame(self.WidgetBP, "Anim_Highlight")
    self.DelayController.DelayPercent = 1
    self.DelayController.CurPercent = 1
  end
  self:SetWidgetLuaBindingValue("ProgressBar_Lorin_Delay_Percent", WeaponInfo.EnergyBar.Per)
  self:SetWidgetLuaBindingValue("ProgressBar_Lorin_Percent", WeaponInfo.EnergyBar.Per)
  self.DelayController.DelayPercent = WeaponInfo.EnergyBar.Per
  self.DelayController.CurPercent = WeaponInfo.EnergyBar.Per
end

function c_UMG_Lorin_StatusBar_New_V2:RegisterEnergyBarController()
  self.EnergyBarController = _SP.MakeClass(EnergyBarControllerClassPath).New(self, "Lorin_StatusBar")
  self.EnergyBarController:RegisterGroup("\232\131\189\233\135\143\230\157\161")
  self.EnergyBarController:SetGroupInitialState("\232\131\189\233\135\143\230\157\161", "\230\153\174\233\128\154")
  self.EnergyBarController:RegisterStates("\232\131\189\233\135\143\230\157\161", {
    {"\230\153\174\233\128\154"},
    {
      "\232\131\189\233\135\143\229\162\158\233\149\191",
      {
        OnEnter = self.OnEnergyIncreaseEnter,
        OnUpdate = self.OnEnergyIncreaseUpdate,
        OnExit = self.OnEnergyIncreaseExit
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
      to = "\230\187\161",
      condition = self.IsEnergyFull
    },
    {
      from = "\232\131\189\233\135\143\229\162\158\233\149\191",
      to = "\230\153\174\233\128\154",
      condition = self.IsEnergyNormal
    }
  })
end

function c_UMG_Lorin_StatusBar_New_V2:OnEnergyFullEnter(FromState, Force, BarPercent, DelayPercent, WeaponInfo)
  if not self.IsFull then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Highlight)
    self.DelayController.DelayPercent = 1
    self.DelayController.CurPercent = 1
    self.IsFull = true
  end
end

function c_UMG_Lorin_StatusBar_New_V2:OnEnergyFullExit(BarPercent, DelayPercent, WeaponInfo)
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Highlight, 0, 1, 1)
  self.IsFull = false
  if self.HightLineMaterial1 then
    self.HightLineMaterial1:SetScalarParameterValue("Percent", BarPercent)
  end
  if self.HightLineMaterial2 then
    self.HightLineMaterial2:SetScalarParameterValue("Percent", BarPercent)
  end
end

function c_UMG_Lorin_StatusBar_New_V2:OnEnergyIncreaseEnter(FromState, Force, BarPercent, DelayPercent, WeaponInfo)
  self.OldBarPercent = self.WeaponInfo and self.WeaponInfo.EnergyBar.Per or WeaponInfo.EnergyBar.Per
  self:OnEnergyIncreaseUpdate(0, BarPercent, DelayPercent, WeaponInfo)
  self:SetWidgetLuaBindingValue("Fx_Img_Highlight01_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("Fx_Img_Highlight02_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Lorin_StatusBar_New_V2:OnEnergyIncreaseUpdate(dt, BarPercent, DelayPercent, WeaponInfo)
  if self.HightLineMaterial1 then
    self.HightLineMaterial1:SetScalarParameterValue("Percent", BarPercent)
  end
  if self.HightLineMaterial2 then
    self.HightLineMaterial2:SetScalarParameterValue("Percent", DelayPercent)
  end
  if 1 == BarPercent and not self.IsFull then
    self.DelayController.DelayPercent = 1
    self.DelayController.CurPercent = 1
  end
  self.OldBarPercent = BarPercent
end

function c_UMG_Lorin_StatusBar_New_V2:OnEnergyIncreaseExit(BarPercent, DelayPercent, WeaponInfo)
  self:OnEnergyIncreaseUpdate(0, BarPercent, DelayPercent, WeaponInfo)
  self:SetWidgetLuaBindingValue("Fx_Img_Highlight01_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("Fx_Img_Highlight02_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Lorin_StatusBar_New_V2:IsEnergyFull(BarPer, DelayPer, WeaponInfo)
  return 0 == self.FloatCompare(BarPer, DelayPer) and 1 == BarPer
end

function c_UMG_Lorin_StatusBar_New_V2:IsEnergyNormal(BarPer, DelayPer, WeaponInfo)
  return 0 == self.FloatCompare(BarPer, DelayPer) and BarPer < 1
end

function c_UMG_Lorin_StatusBar_New_V2:IsEnergyIncrease(BarPer, DelayPer, WeaponInfo)
  return self.FloatCompare(BarPer, DelayPer) > 0 and BarPer < 1
end

function c_UMG_Lorin_StatusBar_New_V2:TryPlayEnergyBeanAminByNum(EnergyBeanData)
  if not EnergyBeanData then
    return
  end
  local EnergyBeanNum = math.floor(EnergyBeanData.Per * MaxEnergyBeanNum + EPS)
  if EnergyBeanNum == self.EnergyBeans then
    return
  end
  if EnergyBeanNum < self.EnergyBeans then
    if 2 == self.EnergyBeans and 0 == EnergyBeanNum then
      self:TryStopAminByNameList({
        "Anim_Bean01_Lightup",
        "Anim_Bean02_Lightup"
      })
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Recover_Dissipate)
      self.EnergyBeans = 0
    else
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Reset)
    end
    return
  end
  self:TryStopAminByNameList({
    "Anim_Recover_Dissipate",
    "Anim_Bean_General"
  })
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Bean_General)
  for i = self.EnergyBeans + 1, EnergyBeanNum do
    local AnimName = "Anim_Bean0" .. tostring(math.floor(i)) .. "_Lightup"
    self.WidgetBP:PlayAnimation(self.WidgetBP[AnimName])
  end
  self.EnergyBeans = EnergyBeanNum
end

function c_UMG_Lorin_StatusBar_New_V2:TryStopAminByNameList(AnimNameTab)
  for _, animName in pairs(AnimNameTab) do
    if self.WidgetBP[animName] then
      local isPlaying = self.WidgetBP:IsAnimationPlaying(self.WidgetBP[animName])
      if isPlaying then
        self.WidgetBP:StopAnimation(self.WidgetBP[animName])
      end
    end
  end
end

function c_UMG_Lorin_StatusBar_New_V2:PlayersPressedSkills()
  if not (self.WeaponInfo and self.WeaponInfo.EnergyBar) or 1 == self.WeaponInfo.EnergyBar.Per then
    return
  elseif self.WeaponInfo.UltSkill and 1 == self.WeaponInfo.UltSkill.Per then
    self.IgnoreOnceSkillHold = true
    self:StateUpdataTime()
    return
  end
  self.IgnoreOnceSkillHold = false
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Empty)
end

function c_UMG_Lorin_StatusBar_New_V2:PlayersReleaseSkills()
  self:TryPlayErrorAnim()
end

function c_UMG_Lorin_StatusBar_New_V2:StateUpdataTime()
  self.HoldTime = 0
  self.HoldStart = true
end

function c_UMG_Lorin_StatusBar_New_V2:UpdateHoldTime(dt)
  if self.HoldStart then
    self.HoldTime = self.HoldTime + dt
    if self.HoldTime >= HoldTime then
      self:EndHoldTime()
    end
  end
end

function c_UMG_Lorin_StatusBar_New_V2:EndHoldTime()
  self.HoldStart = false
  self.IgnoreOnceSkillHold = false
end

function c_UMG_Lorin_StatusBar_New_V2:TryPlayErrorAnim()
  if self.IgnoreOnceSkillHold then
    self.IgnoreOnceSkillHold = false
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Empty)
  end
end

function c_UMG_Lorin_StatusBar_New_V2.FloatCompare(a, b, eps)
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

function c_UMG_Lorin_StatusBar_New_V2:PlayAnimationLastFrame(WidgetBP, AnimationName)
  local anim = AnimationName and WidgetBP and WidgetBP[AnimationName]
  if not anim then
    _SP.Logger.LogError("c_UMG_Grimm_StatusBar_New_V2:PlayAnimationLastFrame \229\138\168\231\148\187\228\184\141\229\173\152\229\156\168: " .. tostring(AnimationName))
    return false
  end
  WidgetBP:PlayAnimation(anim, math.max(anim:GetEndTime() - 0.02, 0))
end

return c_UMG_Lorin_StatusBar_New_V2
