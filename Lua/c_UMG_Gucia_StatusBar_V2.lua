local c_UMG_Gucia_StatusBar_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Controller/c_UMG_Base_StatusBar_V2")
local EnergyBarControllerClassPath = "Module/CommonSubModule/SubModule_SkillUIMgr/EnergyBarController/It_EnergyBarController"
local lt_StatusBarDelayV3ClassPath = "Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Util/lt_StatusBarDelayV3"
local DelayControllerClassPath = "Module/CommonSubModule/SubModule_SkillUIMgr/EnergyBarController/It_DelayController"
local EPS = 1.0E-4

function c_UMG_Gucia_StatusBar_V2:OnInitialize()
  self.Super.Super:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_Delay_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Normal_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Fx_Img_Highlight1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Bottle_Delay_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Bottle_Percent = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  self:ResetData()
  self:RegisterEnergyBarController()
  self:RegisterZanShinBarController()
  self.DelayController = _SP.MakeClass(DelayControllerClassPath).New()
end

function c_UMG_Gucia_StatusBar_V2:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
  if self.DelayController_Energy then
    self.DelayController_Energy:OnDestruct()
  end
end

function c_UMG_Gucia_StatusBar_V2:OnShow()
  self:ResetData()
  self.ZanShinBarController:Start()
  self.EnergyBarController:Start()
end

function c_UMG_Gucia_StatusBar_V2:OnHidden()
  self.WidgetBP:StopAllAnimations()
  self.ZanShinBarController:Stop()
  self.EnergyBarController:Stop()
end

function c_UMG_Gucia_StatusBar_V2:RegisterZanShinBarController()
  self.ZanShinBarController = _SP.MakeClass(EnergyBarControllerClassPath).New(self, "Gucia_ZanShinBar")
  self.ZanShinBarController:RegisterGroup("\230\174\139\229\191\131\230\157\161")
  self.ZanShinBarController:SetGroupInitialState("\230\174\139\229\191\131\230\157\161", "\230\153\174\233\128\154")
  self.ZanShinBarController:RegisterStates("\230\174\139\229\191\131\230\157\161", {
    {
      "\230\153\174\233\128\154",
      {
        OnEnter = self.OnZanShinBarNormalEnter,
        OnExit = self.OnZanShinBarNormalExit
      }
    },
    {
      "\232\131\189\233\135\143\231\167\175\230\148\146",
      {
        OnEnter = self.OnEnergyAccumulateEnter,
        OnUpdate = self.OnEnergyAccumulateUpdate,
        OnExit = self.OnEnergyAccumulateExit
      }
    },
    {
      "\232\131\189\233\135\143\229\162\158\233\149\191",
      {
        OnEnter = self.OnZanShinBarIncreaseEnter,
        OnUpdate = self.OnZanShinBarIncreaseUpdate
      }
    },
    {
      "\230\187\161",
      {
        OnEnter = self.OnZanShinBarFullEnter,
        OnExit = self.OnZanShinBarFullExit
      }
    }
  })
  self.ZanShinBarController:RegisterStateTransitions("\230\174\139\229\191\131\230\157\161", {
    {
      from = "\230\187\161",
      to = "\230\153\174\233\128\154",
      condition = self.IsZanShinBarOutFull
    },
    {
      from = "\230\153\174\233\128\154",
      to = "\232\131\189\233\135\143\231\167\175\230\148\146",
      condition = self.IsZanShinBarAccumulate
    },
    {
      from = "\230\153\174\233\128\154",
      to = "\230\187\161",
      condition = self.IsZanShinBarFull
    },
    {
      from = "\232\131\189\233\135\143\231\167\175\230\148\146",
      to = "\232\131\189\233\135\143\229\162\158\233\149\191",
      condition = self.IsZanShinBarIncrease
    },
    {
      from = "\232\131\189\233\135\143\231\167\175\230\148\146",
      to = "\230\153\174\233\128\154",
      condition = self.IsZanShinBarNormal
    },
    {
      from = "\232\131\189\233\135\143\229\162\158\233\149\191",
      to = "\232\131\189\233\135\143\231\167\175\230\148\146",
      condition = self.IsZanShinBarAccumulate
    },
    {
      from = "\232\131\189\233\135\143\229\162\158\233\149\191",
      to = "\230\153\174\233\128\154",
      condition = self.IsZanShinBarNormal
    },
    {
      from = "\232\131\189\233\135\143\229\162\158\233\149\191",
      to = "\230\187\161",
      condition = self.IsZanShinBarFull
    }
  })
end

function c_UMG_Gucia_StatusBar_V2:RegisterEnergyBarController()
  local NeedDelayTime = self.WidgetBP.NeedDelayTime_Energy or 0.2
  local ChaseMultiplier = self.WidgetBP.ChaseMultiplier_Energy or 10
  self.DelayController_Energy = _SP.MakeClass(lt_StatusBarDelayV3ClassPath).New(0, 1, NeedDelayTime, ChaseMultiplier, 1)
  self.EnergyBarController = _SP.MakeClass(EnergyBarControllerClassPath).New(self, "Gucia_StatusBar")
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

function c_UMG_Gucia_StatusBar_V2:UpdateEnergyInfoByTick(WeaponIdInfo, dt)
  if not self.bIsShow then
    return
  end
  self:ResetAllStates(WeaponIdInfo)
  self.DelayController_Energy:UpdatePercent(WeaponIdInfo.EnergyBar.Per, dt)
  local DelayPercent = self.DelayController_Energy.DelayPercent
  local CurPercent = self.DelayController_Energy.CurPercent
  self.EnergyBarController:Update(dt, CurPercent, DelayPercent, WeaponIdInfo)
  local ZanShinDelayPercent = math.min((WeaponIdInfo.ZanShinBar.Cur + WeaponIdInfo.ZanShinBarBlur.Cur) / WeaponIdInfo.ZanShinBar.Max, 1)
  self.ZanShinBarController:Update(dt, WeaponIdInfo.ZanShinBar.Per, ZanShinDelayPercent, WeaponIdInfo)
  if self.OldZanShinBarPer ~= WeaponIdInfo.ZanShinBar.Per or self.OldZanShinDelayPercent ~= ZanShinDelayPercent then
    self.OldZanShinBarPer = WeaponIdInfo.ZanShinBar.Per
    self.OldZanShinDelayPercent = ZanShinDelayPercent
  end
end

function c_UMG_Gucia_StatusBar_V2:ResetData()
  self.OldZanShinBarPer = 0
  self.OldZanShinDelayPercent = 0
  self.IsIncrease = false
  self.ResetAllState = true
  self.Material = self.WidgetBP.Fx_Img_Highlight1:GetDynamicMaterial()
  self:SetWidgetLuaBindingValue("Fx_Img_Highlight1_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Gucia_StatusBar_V2:ResetAllStates(WeaponIdInfo)
  if not self.ResetAllState then
    return
  end
  self.ResetAllState = false
  self:SetWidgetLuaBindingValue("ProgressBar_Normal_Percent", WeaponIdInfo.EnergyBar.Per)
  self:SetWidgetLuaBindingValue("ProgressBar_Delay_Percent", WeaponIdInfo.EnergyBar.Per)
  if 1 == WeaponIdInfo.EnergyBar.Per then
    self:PlayAnimationLastFrame(self.WidgetBP, "Anim_Energy_full")
  else
    self:PlayAnimationLastFrame(self.WidgetBP, "Anim_Energy_Emptied")
  end
  self:SetWidgetLuaBindingValue("ProgressBar_Bottle_Delay_Percent", WeaponIdInfo.ZanShinBar.Per)
  self:SetWidgetLuaBindingValue("ProgressBar_Bottle_Percent", WeaponIdInfo.ZanShinBar.Per)
  if 1 == WeaponIdInfo.ZanShinBar.Per then
    self:PlayAnimationLastFrame(self.WidgetBP, "Anim_Bottle_full")
  else
    self:PlayAnimationLastFrame(self.WidgetBP, "Anim_Bottle_full_Emptied")
  end
end

function c_UMG_Gucia_StatusBar_V2:OnEnergyNormalUpdate(dt, CurPercent, DelayPercent, WeaponIdInfo)
  self:SetWidgetLuaBindingValue("ProgressBar_Normal_Percent", CurPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_Delay_Percent", CurPercent)
end

function c_UMG_Gucia_StatusBar_V2:OnEnergyIncreaseEnter(FromState, Force, CurPercent, DelayPercent, WeaponIdInfo)
  self:SetWidgetLuaBindingValue("Fx_Img_Highlight1_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Gucia_StatusBar_V2:OnEnergyIncreaseUpdate(dt, CurPercent, DelayPercent, WeaponIdInfo)
  if self.Material then
    self.Material:SetScalarParameterValue("Percent", CurPercent)
  end
  self:SetWidgetLuaBindingValue("ProgressBar_Normal_Percent", DelayPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_Delay_Percent", CurPercent)
end

function c_UMG_Gucia_StatusBar_V2:OnEnergyIncreaseExit(CurPercent, DelayPercent, WeaponIdInfo)
  self:SetWidgetLuaBindingValue("Fx_Img_Highlight1_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Gucia_StatusBar_V2:OnEnergyFullEnter(FromState, Force, CurPercent, DelayPercent, WeaponIdInfo)
  self:TryStopAminByNameList({
    "Anim_Energy_Emptied"
  })
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_full)
end

function c_UMG_Gucia_StatusBar_V2:OnEnergyFullExit(CurPercent, DelayPercent, WeaponIdInfo)
  self:TryStopAminByNameList({
    "Anim_Energy_full"
  })
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Emptied)
end

function c_UMG_Gucia_StatusBar_V2:OnZanShinBarNormalEnter(FromState, Force, CurPercent, GrayStripPer, WeaponIdInfo)
  if "\232\131\189\233\135\143\231\167\175\230\148\146" == FromState then
    self:TryStopAminByNameList({
      "Anim_Bottle_Accumulate"
    })
    self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Bottle_Emptied)
  else
    self:SetWidgetLuaBindingValue("ProgressBar_Bottle_Delay_Percent", CurPercent)
    self:SetWidgetLuaBindingValue("ProgressBar_Bottle_Percent", CurPercent)
  end
end

function c_UMG_Gucia_StatusBar_V2:OnZanShinBarNormalExit(CurPercent, GrayStripPer, WeaponIdInfo)
  self:SetWidgetLuaBindingValue("ProgressBar_Bottle_Delay_Percent", CurPercent)
  self:SetWidgetLuaBindingValue("ProgressBar_Bottle_Percent", CurPercent)
end

function c_UMG_Gucia_StatusBar_V2:OnEnergyAccumulateEnter(FromState, Force, CurPercent, GrayStripPer, WeaponIdInfo)
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Bottle_Accumulate)
end

function c_UMG_Gucia_StatusBar_V2:OnEnergyAccumulateUpdate(dt, CurPercent, GrayStripPer, WeaponIdInfo)
  self:SetWidgetLuaBindingValue("ProgressBar_Bottle_Delay_Percent", GrayStripPer)
end

function c_UMG_Gucia_StatusBar_V2:OnEnergyAccumulateExit(CurPercent, GrayStripPer, WeaponIdInfo)
  self:TryStopAminByNameList({
    "Anim_Bottle_Accumulate"
  })
end

function c_UMG_Gucia_StatusBar_V2:OnZanShinBarIncreaseEnter(FromState, Force, CurPercent, GrayStripPer, WeaponIdInfo)
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Bottle_Gather)
  if 1 ~= CurPercent then
    self:StartDelay_ZanShinBar(CurPercent)
    self.IsIncrease = true
  else
    self.IsIncrease = false
    self:SetWidgetLuaBindingValue("ProgressBar_Bottle_Delay_Percent", CurPercent)
    self:SetWidgetLuaBindingValue("ProgressBar_Bottle_Percent", CurPercent)
  end
end

function c_UMG_Gucia_StatusBar_V2:OnZanShinBarIncreaseUpdate(dt, CurPercent, GrayStripPer, WeaponIdInfo)
  if 1 == CurPercent then
    self.IsIncrease = false
    self.DelayController:UnRegisterDelay("ZanShinBarIncrease")
    self:SetWidgetLuaBindingValue("ProgressBar_Bottle_Delay_Percent", CurPercent)
    self:SetWidgetLuaBindingValue("ProgressBar_Bottle_Percent", CurPercent)
    return
  end
  if self.DelayTargetValue ~= CurPercent then
    self:StartDelay_ZanShinBar(CurPercent)
  end
  self.DelayController:OnUpdate(dt)
  local DelayPercent = self.DelayController:TryGetDelayValueByKey("ZanShinBarIncrease") or self.DelayTargetValue
  self:SetWidgetLuaBindingValue("ProgressBar_Bottle_Delay_Percent", GrayStripPer)
  self:SetWidgetLuaBindingValue("ProgressBar_Bottle_Percent", DelayPercent)
  if DelayPercent == self.DelayTargetValue then
    self.IsIncrease = false
  end
end

function c_UMG_Gucia_StatusBar_V2:OnZanShinBarFullEnter(FromState, Force, CurPercent, GrayStripPer, WeaponIdInfo)
  self:TryStopAminByNameList({
    "Anim_Bottle_full_Emptied"
  })
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Bottle_full)
end

function c_UMG_Gucia_StatusBar_V2:OnZanShinBarFullExit(CurPercent, GrayStripPer, WeaponIdInfo)
  self:TryStopAminByNameList({
    "Anim_Bottle_full"
  })
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Bottle_full_Emptied)
end

function c_UMG_Gucia_StatusBar_V2:IsZanShinBarNormal(CurPercent, GrayStripPer, WeaponIdInfo)
  return 0 == self.FloatCompare(CurPercent, GrayStripPer) and not self.IsIncrease and 1 ~= CurPercent
end

function c_UMG_Gucia_StatusBar_V2:IsZanShinBarFull(CurPercent, GrayStripPer, WeaponIdInfo)
  return 1 == CurPercent and not self.IsIncrease
end

function c_UMG_Gucia_StatusBar_V2:IsZanShinBarAccumulate(CurPercent, GrayStripPer, WeaponIdInfo)
  return 0 ~= self.FloatCompare(CurPercent, GrayStripPer)
end

function c_UMG_Gucia_StatusBar_V2:IsZanShinBarIncrease(CurPercent, GrayStripPer, WeaponIdInfo)
  return CurPercent > self.OldZanShinBarPer
end

function c_UMG_Gucia_StatusBar_V2:IsZanShinBarOutFull(CurPercent, GrayStripPer, WeaponIdInfo)
  return 1 ~= CurPercent
end

function c_UMG_Gucia_StatusBar_V2:StartDelay_ZanShinBar(TargetValue)
  local DelayData = {
    CurValue = self.OldZanShinBarPer,
    TargetValue = TargetValue,
    DelayValue = self.WidgetBP.DelayValue_ZanShin or 0.5,
    DelayMode = self.WidgetBP.DelayMod_ZanShin or self.DelayController.DelayMode.Scheduled,
    ForcedReset = true
  }
  self.DelayTargetValue = TargetValue
  self.DelayController:RegisterDelay("ZanShinBarIncrease", DelayData)
end

function c_UMG_Gucia_StatusBar_V2:IsEnergyNormal(CurPercent, DelayPercent, WeaponIdInfo)
  return 0 == self.FloatCompare(CurPercent, DelayPercent) and 1 ~= CurPercent
end

function c_UMG_Gucia_StatusBar_V2:IsEnergyFull(CurPercent, DelayPercent, WeaponIdInfo)
  return 0 == self.FloatCompare(CurPercent, DelayPercent) and 1 == CurPercent
end

function c_UMG_Gucia_StatusBar_V2:IsEnergyIncrease(CurPercent, DelayPercent, WeaponIdInfo)
  return 1 == self.FloatCompare(CurPercent, DelayPercent)
end

function c_UMG_Gucia_StatusBar_V2:IsEnergyStopIncrease(CurPercent, DelayPercent, WeaponIdInfo)
  return self:IsEnergyNormal(CurPercent, DelayPercent, WeaponIdInfo) or self:IsEnergyFull(CurPercent, DelayPercent, WeaponIdInfo)
end

function c_UMG_Gucia_StatusBar_V2.FloatCompare(a, b, eps)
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

function c_UMG_Gucia_StatusBar_V2:PlayAnimationLastFrame(WidgetBP, AnimationName)
  local anim = AnimationName and WidgetBP and WidgetBP[AnimationName]
  if not anim then
    _SP.Logger.LogError("c_UMG_Grimm_StatusBar_New_V2:PlayAnimationLastFrame \229\138\168\231\148\187\228\184\141\229\173\152\229\156\168: " .. tostring(AnimationName))
    return false
  end
  WidgetBP:PlayAnimation(anim, math.max(anim:GetEndTime() - 0.02, 0))
end

function c_UMG_Gucia_StatusBar_V2:TryStopAminByNameList(AnimNameTab)
  for _, animName in pairs(AnimNameTab) do
    local isPlaying = self.WidgetBP:IsAnimationPlaying(self.WidgetBP[animName])
    if isPlaying then
      self.WidgetBP:StopAnimation(self.WidgetBP[animName])
    end
  end
end

return c_UMG_Gucia_StatusBar_V2
