local c_UMG_Skink_StatusBar_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Controller/c_UMG_Base_StatusBar_V2")
local EnergyBarControllerClassPath = "Module/CommonSubModule/SubModule_SkillUIMgr/EnergyBarController/It_EnergyBarController"
local EPS = 1.0E-4
local MaxEnergyNum = 6
local BaseEffectName = "Image_0"
local HeavyHitTime = 0.2

function c_UMG_Skink_StatusBar_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_Skink_Percent = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self.Super.Super:OnInitialize()
  self:RegisterEnergyBarController()
  self.HightLineMaterial = self.WidgetBP.Fx_Mask_andi:GetDynamicMaterial()
  if self.HightLineMaterial then
    self.HightLineMaterial:SetScalarParameterValue("Padding", 0)
  end
  self.MaterialParameterValues = self.WidgetBP.MaterialParameterValues:ToTable()
end

function c_UMG_Skink_StatusBar_V2:OnUnInitialize()
  self:UnRegisterEnergyBarController()
end

function c_UMG_Skink_StatusBar_V2:OnShow()
  self:ResetData()
  self:BindInputEvent()
  self:BindUpdateEnergyValueShow()
  self.EnergyBarController:Start()
end

function c_UMG_Skink_StatusBar_V2:OnHidden()
  self:UnbindInputEvent()
  self:UnbindUpdateEnergyValueShow()
  self.EnergyBarController:Stop()
end

function c_UMG_Skink_StatusBar_V2:UpdateEnergyInfoByTick(WeaponInfo, dt)
  if not self.bIsShow then
    return
  end
  local EnergyNum = math.floor((WeaponInfo.EnergyBar.Per + EPS) * MaxEnergyNum)
  self.OldNum = self.OldNum or EnergyNum
  if self.IsResetAllStates then
    self.IsResetAllStates = false
    if self.OldNum == EnergyNum then
      self:ResetAllStates(WeaponInfo)
    end
  end
  self:UpdataPressedTime(dt)
  self.EnergyBarController:Update(dt, self.OldNum, EnergyNum, WeaponInfo)
  self.OldNum = EnergyNum
end

function c_UMG_Skink_StatusBar_V2:ResetAllStates(WeaponInfo)
  self:SetWidgetLuaBindingValue("ProgressBar_Skink_Percent", WeaponInfo.EnergyBar.Per)
  if 1 == WeaponInfo.EnergyBar.Per then
    self:PlayAnimationLastFrame(self.WidgetBP, "Anim_Energy_Full")
  else
    self:PlayAnimationLastFrame(self.WidgetBP, "Anim_Energy_Long")
  end
end

function c_UMG_Skink_StatusBar_V2:ResetData()
  self.StartPressed = false
  self.IsResetAllStates = true
end

function c_UMG_Skink_StatusBar_V2:BindInputEvent()
  self:UnbindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if not InputSys then
    return
  end
  self.LK_Key_E_Handle.Pressed = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_E, UE.ESPInputTriggerType.Pressed, self, self.PlayersPressedSkills)
  self.LK_Key_E_Handle.Released = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_E, UE.ESPInputTriggerType.Released, self, self.PlayersReleaseSkills)
end

function c_UMG_Skink_StatusBar_V2:UnbindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys and self.LK_Key_E_Handle then
    for k, v in pairs(self.LK_Key_E_Handle) do
      InputSys:UnBindLogicKeyEvent(v)
    end
  end
  self.LK_Key_E_Handle = {}
end

function c_UMG_Skink_StatusBar_V2:PlayersPressedSkills()
  self.StartPressed = true
  self.IsHeavyHit = false
  self.PressedTime = 0
end

function c_UMG_Skink_StatusBar_V2:PlayersReleaseSkills()
  if not self.IsHeavyHit then
    self.StartPressed = false
    if not self.OldNum or self.OldNum <= 0 then
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Empty)
    end
  end
end

function c_UMG_Skink_StatusBar_V2:UpdataPressedTime(dt)
  if not self.StartPressed then
    return
  end
  self.PressedTime = self.PressedTime + dt
  if self.PressedTime > HeavyHitTime then
    self.StartPressed = false
    self.IsHeavyHit = true
    if not self.OldNum or self.OldNum < MaxEnergyNum then
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Empty_All)
    end
  end
end

function c_UMG_Skink_StatusBar_V2:BindUpdateEnergyValueShow()
  self.UpdateEnergyValueShowHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UpdateEnergyValueShow, self, self.UpdateEnergyValueShow)
end

function c_UMG_Skink_StatusBar_V2:UnbindUpdateEnergyValueShow()
  if self.UpdateEnergyValueShowHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UpdateEnergyValueShowHandle)
  end
end

function c_UMG_Skink_StatusBar_V2:SaveEnergyValue(InEnergyPer)
  if self.EnergyValue then
    self:UpdateEnergyValueShow()
  end
  self.EnergyValue = InEnergyPer
end

function c_UMG_Skink_StatusBar_V2:UpdateEnergyValueShow()
  if self.EnergyValue then
    self:SetWidgetLuaBindingValue("ProgressBar_Skink_Percent", self.EnergyValue)
  end
  self.EnergyValue = nil
end

function c_UMG_Skink_StatusBar_V2:SetEffectVisibilityUseInterval(InStart, InEnd)
  if not InStart or not InEnd then
    return
  end
  for i = 1, MaxEnergyNum do
    local Widget = self.WidgetBP[BaseEffectName .. i]
    if Widget then
      if InStart < i and i <= InEnd then
        Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      else
        Widget:SetVisibility(UE.ESlateVisibility.Hidden)
      end
    end
  end
  if self.HightLineMaterial then
    local StartValue = self:GetWidgetMaterialParameterVector2D(InStart)
    local EndValue = self:GetWidgetMaterialParameterVector2D(InEnd - 1)
    if StartValue then
      self.HightLineMaterial:SetScalarParameterValue("Percent2", StartValue.X)
    end
    if EndValue then
      self.HightLineMaterial:SetScalarParameterValue("Percent", EndValue.Y)
    end
  end
end

function c_UMG_Skink_StatusBar_V2:GetWidgetMaterialParameterVector2D(InIndex)
  if InIndex < 0 or InIndex > MaxEnergyNum - 1 then
    return nil
  end
  return self.MaterialParameterValues[InIndex + 1]
end

function c_UMG_Skink_StatusBar_V2:RegisterEnergyBarController()
  self.EnergyBarController = _SP.MakeClass(EnergyBarControllerClassPath).New(self, "Skink_StatusBar")
  self.EnergyBarController:RegisterGroup("\232\131\189\233\135\143\230\157\161")
  self.EnergyBarController:SetGroupInitialState("\232\131\189\233\135\143\230\157\161", "\230\153\174\233\128\154")
  self.EnergyBarController:RegisterStates("\232\131\189\233\135\143\230\157\161", {
    {
      "\230\153\174\233\128\154",
      {
        OnEnter = self.OnEnergyNormalEnter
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
        OnEnter = self.OnEnergyFullEnter
      }
    }
  })
  self.EnergyBarController:RegisterStateTransitions("\232\131\189\233\135\143\230\157\161", {
    {
      from = "\230\187\161",
      to = "\230\153\174\233\128\154",
      condition = self.IsEnergyNil
    },
    {
      from = "\230\187\161",
      to = "\229\135\143\229\176\145\231\187\143\232\191\135\233\152\136\229\128\188",
      condition = self.IsSubToEnergyThreshold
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
      to = "\230\187\161",
      condition = self.IsEnergyFull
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

function c_UMG_Skink_StatusBar_V2:UnRegisterEnergyBarController()
  self.EnergyBarController:Stop()
  self.EnergyBarController:OnDestruct()
  self.EnergyBarController = nil
end

function c_UMG_Skink_StatusBar_V2:OnEnergyNormalEnter(FromState, Force, OldNum, NowNum, WeaponInfo)
  if "\230\187\161" == FromState then
    self:SetWidgetLuaBindingValue("ProgressBar_Skink_Percent", WeaponInfo.EnergyBar.Per)
    self:TryStopAminByNameList({
      "Anim_Energy_Full",
      "Anim_Energy_Full_Dis"
    })
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Long)
  end
end

function c_UMG_Skink_StatusBar_V2:OnEnergyAddToThresholdEnter(FromState, Force, OldNum, NowNum, WeaponInfo)
  self:SetWidgetLuaBindingValue("ProgressBar_Skink_Percent", WeaponInfo.EnergyBar.Per)
  self:TryStopAminByNameList({
    "Anim_Energy_Consumption"
  })
  self:SetEffectVisibilityUseInterval(OldNum, NowNum)
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Increase)
end

function c_UMG_Skink_StatusBar_V2:OnEnergySubToThresholdEnter(FromState, Force, OldNum, NowNum, WeaponInfo)
  if "\230\187\161" == FromState then
    self:TryStopAminByNameList({
      "Anim_Energy_Full",
      "Anim_Energy_Long"
    })
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Full_Dis)
  end
  self:SaveEnergyValue(WeaponInfo.EnergyBar.Per)
  self:TryStopAminByNameList({
    "Anim_Energy_Increase"
  })
  self:SetEffectVisibilityUseInterval(NowNum, OldNum)
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Consumption)
end

function c_UMG_Skink_StatusBar_V2:OnEnergyFullEnter(FromState, Force, OldNum, NowNum, WeaponInfo)
  self:SetWidgetLuaBindingValue("ProgressBar_Skink_Percent", WeaponInfo.EnergyBar.Per)
  self:TryStopAminByNameList({
    "Anim_Energy_Long"
  })
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Full)
end

function c_UMG_Skink_StatusBar_V2:IsEnergyNormal(OldNum, NowNum, WeaponInfo)
  return NowNum ~= MaxEnergyNum
end

function c_UMG_Skink_StatusBar_V2:IsEnergyFull(OldNum, NowNum, WeaponInfo)
  return NowNum == MaxEnergyNum
end

function c_UMG_Skink_StatusBar_V2:IsEnergyNil(OldNum, NowNum, WeaponInfo)
  return 0 == NowNum
end

function c_UMG_Skink_StatusBar_V2:IsAddToEnergyThreshold(OldNum, NowNum, WeaponInfo)
  return OldNum < NowNum
end

function c_UMG_Skink_StatusBar_V2:IsSubToEnergyThreshold(OldNum, NowNum, WeaponInfo)
  return NowNum < OldNum
end

function c_UMG_Skink_StatusBar_V2.FloatCompare(a, b, eps)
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

function c_UMG_Skink_StatusBar_V2:PlayAnimationLastFrame(WidgetBP, AnimationName)
  local anim = AnimationName and WidgetBP and WidgetBP[AnimationName]
  if not anim then
    _SP.Logger.LogError("c_UMG_Grimm_StatusBar_New_V2:PlayAnimationLastFrame \229\138\168\231\148\187\228\184\141\229\173\152\229\156\168: " .. tostring(AnimationName))
    return false
  end
  WidgetBP:PlayAnimation(anim, math.max(anim:GetEndTime() - 0.02, 0))
end

function c_UMG_Skink_StatusBar_V2:TryStopAminByNameList(AnimNameTab)
  for _, animName in pairs(AnimNameTab) do
    local isPlaying = self.WidgetBP:IsAnimationPlaying(self.WidgetBP[animName])
    if isPlaying then
      self.WidgetBP:StopAnimation(self.WidgetBP[animName])
    end
  end
end

return c_UMG_Skink_StatusBar_V2
