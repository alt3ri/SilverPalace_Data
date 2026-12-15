local c_UMG_Tinsley_StatusBar_V2 = _SP.MakeClass("Module/CommonSubModule/SubModule_SkillUIMgr/SkillUI_Base/Controller/c_UMG_Base_StatusBar_V2")
local MaxWeaponsBayNum = 4
local AnimLinkList = {
  "A",
  "B",
  "C"
}
local AnimType = {
  Stop = 1,
  Remove = 2,
  Add = 3
}

function c_UMG_Tinsley_StatusBar_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Switcher_01_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Switcher_02_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Switcher_03_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  self.Super.Super:OnInitialize()
  self.IsSwitching = false
  self.BulletCompartmentStatus_Now = {}
  self.BulletCompartmentStatus = {}
end

function c_UMG_Tinsley_StatusBar_V2:OnUnInitialize()
  self.Super.Super:OnUnInitialize()
end

function c_UMG_Tinsley_StatusBar_V2:OnShow()
  self:ResetData()
  self:BindInputEvent()
end

function c_UMG_Tinsley_StatusBar_V2:OnHidden()
  self:UnbindInputEvent()
end

function c_UMG_Tinsley_StatusBar_V2:BindInputEvent()
  self:UnbindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if not InputSys then
    return
  end
  self.LK_Key_E_Handle.Pressed = InputSys:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.Fighting, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_E, UE.ESPInputTriggerType.Pressed, self, self.PlayersPressedSkills)
end

function c_UMG_Tinsley_StatusBar_V2:UnbindInputEvent()
  local InputSys = self:GetOtherSubModule("InputSystem")
  if InputSys and self.LK_Key_E_Handle then
    for k, v in pairs(self.LK_Key_E_Handle) do
      InputSys:UnBindLogicKeyEvent(v)
    end
  end
  self.LK_Key_E_Handle = {}
end

function c_UMG_Tinsley_StatusBar_V2:PlayersPressedSkills()
  if self.BulletCompartmentStatus and (self.BulletCompartmentStatus[MaxWeaponsBayNum] ~= UE.ESPTinsleyAmmoType.None or self.BulletCompartmentStatus[1] ~= UE.ESPTinsleyAmmoType.None) then
    return
  end
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Energy_Empty)
end

function c_UMG_Tinsley_StatusBar_V2:ResetData()
  self.ResetAllState = true
end

function c_UMG_Tinsley_StatusBar_V2:UpdateEnergyInfoByTick(WeaponInfo, dt)
  if not self.bIsShow then
    return
  end
  self:ResetAllStates(WeaponInfo)
  self.BulletCompartmentStatus_Now = WeaponInfo
  local frontChanged, frontIsAdd, lastChanged, lastIsAdd = self:IsAmmunitionNeedSwitch()
  if not (frontChanged or lastChanged) or self.IsSwitching then
    return
  end
  self.IsSwitching = true
  _SP.Logger.Log("c_UMG_Tinsley_StatusBar_V2: \230\163\128\230\181\139\229\136\176\229\143\152\229\140\150 \229\188\185\228\187\147")
  if frontChanged then
    if frontIsAdd then
      for i = 1, MaxWeaponsBayNum - 1 do
        self:PlayAddAmmunitionAnim(i)
      end
    else
      self:PlayRemoveAmmunitionAnim()
    end
  end
  if lastChanged then
    _SP.Logger.Log("c_UMG_Tinsley_StatusBar_V2: \229\188\186\229\140\150\229\188\185\232\136\177\229\143\152\229\140\150 " .. (lastIsAdd and "\229\162\158\229\138\160" or "\229\135\143\229\176\145"))
    self:PlayChargedShotAnim(lastIsAdd)
    self.IsSwitching = false
  end
end

function c_UMG_Tinsley_StatusBar_V2:ResetAllStates(WeaponInfo)
  if not self.ResetAllState then
    return
  end
  self.ResetAllState = false
  self.WidgetBP:StopAllAnimations()
  self.BulletCompartmentStatus_Now = WeaponInfo
  self.BulletCompartmentStatus = {}
  for i = 1, MaxWeaponsBayNum do
    self.BulletCompartmentStatus[i] = self.BulletCompartmentStatus_Now[i]
  end
  _SP.Logger.Log("c_UMG_Tinsley_StatusBar_V2:ResetAllStates \229\136\157\229\167\139\229\140\150\229\188\185\228\187\147\230\149\176\230\141\174")
  for i = 1, MaxWeaponsBayNum do
    local Value = self.BulletCompartmentStatus_Now[i]
    if Value == UE.ESPTinsleyAmmoType.None then
      if i == MaxWeaponsBayNum then
        self:PlayAnimationLastFrame(self.WidgetBP, "Anim_ExBullet_Out")
      else
        self:PlayAnimationLastFrame(self.WidgetBP, self:GetRemoveAnimName(i))
      end
    elseif Value == UE.ESPTinsleyAmmoType.SingleShot then
      self:SetWidgetLuaBindingValue("Switcher_0" .. math.floor(i) .. "_ActiveWidgetIndex", 0)
      self:PlayAnimationLastFrame(self.WidgetBP, self:GetAddAnimName(i))
    elseif Value == UE.ESPTinsleyAmmoType.TripleShot then
      self:SetWidgetLuaBindingValue("Switcher_0" .. math.floor(i) .. "_ActiveWidgetIndex", 1)
      self:PlayAnimationLastFrame(self.WidgetBP, self:GetAddAnimName(i))
    elseif Value == UE.ESPTinsleyAmmoType.ChargedShot and i == MaxWeaponsBayNum then
      self:PlayAnimationLastFrame(self.WidgetBP, "Anim_ExBullet_In")
    end
    _SP.Logger.Log("c_UMG_Tinsley_StatusBar_V2:ResetAllStates \229\188\185\228\187\147 :" .. i .. " \231\138\182\230\128\129 " .. Value)
  end
  _SP.Logger.Log("c_UMG_Tinsley_StatusBar_V2:ResetAllStates \229\136\157\229\167\139\229\140\150\229\188\185\228\187\147 \229\174\140\230\136\144")
end

function c_UMG_Tinsley_StatusBar_V2:IsAmmunitionNeedSwitch()
  local old = self.BulletCompartmentStatus
  local now = self.BulletCompartmentStatus_Now
  local oldCount, newCount = 0, 0
  local frontChanged = false
  for i = 1, MaxWeaponsBayNum - 1 do
    if old[i] ~= UE.ESPTinsleyAmmoType.None then
      oldCount = oldCount + 1
    end
    if now[i] ~= UE.ESPTinsleyAmmoType.None then
      newCount = newCount + 1
    end
    if old[i] ~= now[i] then
      frontChanged = true
    end
  end
  local frontIsAdd = frontChanged and oldCount < newCount
  local lastChanged = old[MaxWeaponsBayNum] ~= now[MaxWeaponsBayNum]
  local lastIsAdd = lastChanged and old[MaxWeaponsBayNum] == UE.ESPTinsleyAmmoType.None
  return frontChanged, frontIsAdd, lastChanged, lastIsAdd
end

function c_UMG_Tinsley_StatusBar_V2:PlayAddAmmunitionAnim(Index, ForceAdd)
  local newType = self.BulletCompartmentStatus_Now[Index]
  local oldType = self.BulletCompartmentStatus[Index]
  local needAdd = ForceAdd or oldType ~= newType
  if newType ~= UE.ESPTinsleyAmmoType.None and needAdd then
    _SP.Logger.Log("c_UMG_Tinsley_StatusBar_V2: \229\188\185\232\136\177\239\188\154 " .. Index .. " \229\173\144\229\188\185\230\183\187\229\138\160 " .. newType)
    local ActiveWidgetIndex = newType == UE.ESPTinsleyAmmoType.TripleShot and 1 or 0
    self:SetWidgetLuaBindingValue("Switcher_0" .. math.floor(Index) .. "_ActiveWidgetIndex", ActiveWidgetIndex)
    self:TryStopAminByNameList({
      self:GetRemoveAnimName(Index)
    })
    self:PlayAnimation_ReceiveEndByTimer(self:GetAddAnimName(Index), 0, 1, 0, 1, false, "PlayAddAmmunitionAnimEnd")
  elseif ForceAdd then
    self:PlayAddAmmunitionAnimEnd()
  end
  self.BulletCompartmentStatus[Index] = newType
end

function c_UMG_Tinsley_StatusBar_V2:PlayAddAmmunitionAnimEnd()
  self.IsSwitching = false
end

function c_UMG_Tinsley_StatusBar_V2:PlayRemoveAmmunitionAnim()
  for i = 2, MaxWeaponsBayNum - 1 do
    local oldType = self.BulletCompartmentStatus[i]
    local newType = self.BulletCompartmentStatus_Now[i]
    local ActiveWidgetIndex = newType == UE.ESPTinsleyAmmoType.TripleShot and 1 or 0
    self:SetWidgetLuaBindingValue("Switcher_0" .. math.floor(i) .. "_ActiveWidgetIndex", ActiveWidgetIndex)
    if newType == UE.ESPTinsleyAmmoType.None then
      self:TryStopAminByNameList({
        self:GetAddAnimName(i)
      })
      self:PlayAnimationLastFrame(self.WidgetBP, self:GetRemoveAnimName(i))
    else
      if oldType ~= UE.ESPTinsleyAmmoType.None and oldType ~= newType then
        self:TryStopAminByNameList({
          self:GetAddAnimName(i)
        })
        self:PlayAnimationLastFrame(self.WidgetBP, self:GetRemoveAnimName(i))
      end
      self:TryStopAminByNameList({
        self:GetRemoveAnimName(i)
      })
      self:PlayAnimationLastFrame(self.WidgetBP, self:GetAddAnimName(i))
    end
    self.BulletCompartmentStatus[i] = newType
  end
  _SP.Logger.Log("c_UMG_Tinsley_StatusBar_V2: \229\188\185\232\141\175\230\182\136\232\128\151")
  self:TryStopAminByNameList({
    self:GetAddAnimName(1)
  })
  self:PlayAnimation_ReceiveEndByTimer(self:GetRemoveAnimName(1), 0, 1, 0, 1, false, "PlayAddAmmunitionAnim", 1, true)
end

function c_UMG_Tinsley_StatusBar_V2:PlayChargedShotAnim(IsAdd)
  self:TryStopAminByNameList({
    IsAdd and "Anim_ExBullet_Out" or "Anim_ExBullet_In"
  })
  self.BulletCompartmentStatus[MaxWeaponsBayNum] = self.BulletCompartmentStatus_Now[MaxWeaponsBayNum]
  self.WidgetBP:PlayAnimation(self.WidgetBP[IsAdd and "Anim_ExBullet_In" or "Anim_ExBullet_Out"])
end

function c_UMG_Tinsley_StatusBar_V2:GetAddAnimName(index)
  return "Anim_Bullet_" .. AnimLinkList[index] .. "_Add"
end

function c_UMG_Tinsley_StatusBar_V2:GetRemoveAnimName(index)
  return "Anim_Bullet_" .. AnimLinkList[index] .. "_Release"
end

function c_UMG_Tinsley_StatusBar_V2:PlayAnimationLastFrame(WidgetBP, AnimationName)
  local anim = AnimationName and WidgetBP and WidgetBP[AnimationName]
  if not anim then
    _SP.Logger.LogError("c_UMG_Tinsley_StatusBar_V2:PlayAnimationLastFrame \229\138\168\231\148\187\228\184\141\229\173\152\229\156\168: " .. tostring(AnimationName))
    return false
  end
  WidgetBP:PlayAnimation(anim, math.max(anim:GetEndTime() - 0.02, 0))
end

function c_UMG_Tinsley_StatusBar_V2:TryStopAminByNameList(AnimNameTab)
  if not AnimNameTab then
    return
  end
  for _, animName in pairs(AnimNameTab) do
    local anim = animName and self.WidgetBP and self.WidgetBP[animName]
    if anim and self.WidgetBP:IsAnimationPlaying(anim) then
      self.WidgetBP:StopAnimation(anim)
    end
  end
end

return c_UMG_Tinsley_StatusBar_V2
