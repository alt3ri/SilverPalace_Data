local lt_MUI_IconState_Duct = _SP.MakeClass("Module/CommonSubModule/SubModule_MapUI/ModuleSystem/IconState/lt_MUI_IconState_Base")
local SELECTED_ICON_ID = 57
local DUCT_DISSOLVE_EDGE_COLOR_LOCKED = UE.FLinearColor(1.0, 0.976754, 0.932292, 1.0)
local DUCT_DISSOLVE_EDGE_COLOR_UNLOCKED = UE.FLinearColor(0.627759, 0.888775, 1.0, 1.0)
local DUCT_DISSOLVE_EDGE_COLOR_SELECTED = UE.FLinearColor(0.645833, 0.562141, 0.402063, 1.0)
local DUCT_COLOR_LOCKED = UE.FLinearColor(0.125, 0.125, 0.125, 1.0)
local DUCT_COLOR_UNLOCKED = UE.FLinearColor(0.154741, 0.343494, 0.817708, 1.0)
local DUCT_COLOR_SELECTED = UE.FLinearColor(1.0, 0.797487, 0.354167, 1.0)
local DuctHorEnum = _SP.DataManager.DataEnumTypeConfig.MapTagType.DuctHor

function lt_MUI_IconState_Duct:InitState()
  self.DuctModule = _SP.ModuleManager.CurrentModule:GetSubModule("Duct")
  if not self.DuctModule then
    _SP.Logger:LogError("lt_MUI_IconState_Duct:InitState DuctModule is nil")
    return
  end
  self.bSelected = false
  self.BindID_DuctStateChange = self.DuctModule:RegisterDuctStateChange(self, self.OnDuctStateChange)
  self:OnDuctStateChange(self.TagInfo.TagID)
  if self.TagInfo.TagType == _SP.DataManager.DataEnumTypeConfig.MapTagType.DuctHor then
    self.MapViewMgr.MapDuctMgr:OnAddDuct(self.TagInfo)
  end
end

function lt_MUI_IconState_Duct:IsHorizontalDuct()
  if not self.DuctModule or not self.DuctModule.GetDuctActorType then
    return false
  end
  local ActorType = self.DuctModule:GetDuctActorType(self.TagInfo.TagID)
  return ActorType == UE.ESPDuctActorType.Horizontal
end

function lt_MUI_IconState_Duct:GetDuctColor()
  local DuctState = _SP.DataManager.DataEnumTypeConfig.DuctState
  if self.bSelected then
    return DUCT_COLOR_SELECTED
  end
  if self.DuctModule and self.DuctModule.GetDuctLockState then
    local State = self.DuctModule:GetDuctLockState(self.TagInfo.TagID)
    if State == DuctState.Unlocked then
      return DUCT_COLOR_UNLOCKED
    end
  end
  return DUCT_COLOR_LOCKED
end

function lt_MUI_IconState_Duct:GetDuctWidget()
  if not (self.MapViewMgr and self.MapViewMgr.MapDuctMgr) or not self.MapViewMgr.MapDuctMgr.TagSign2Widget then
    return nil
  end
  return self.MapViewMgr.MapDuctMgr.TagSign2Widget[self.TagInfo.TagSign]
end

function lt_MUI_IconState_Duct:GetBaseTextureByStateIndex(StateIndex)
  local Widget = self:GetDuctWidget()
  if not Widget or not Widget.BaseTextureList then
    return nil
  end
  local List = Widget.BaseTextureList
  if List.Num and List.GetRef then
    if List:Num() >= StateIndex + 1 then
      return List:GetRef(StateIndex + 1)
    end
    return nil
  end
  return List[StateIndex + 1]
end

function lt_MUI_IconState_Duct:GetSplineMatDyn()
  if not (self.MapViewMgr and self.MapViewMgr.MapDuctMgr) or not self.MapViewMgr.MapDuctMgr.GetDuctSplineWidget then
    return nil
  end
  local SplineWidget = self.MapViewMgr.MapDuctMgr:GetDuctSplineWidget(self.TagInfo.TagSign)
  if not SplineWidget then
    self:RegSplineCb()
    return nil
  end
  if not SplineWidget.GetSplineMaterialInstanceDynamic then
    return nil
  end
  return SplineWidget:GetSplineMaterialInstanceDynamic()
end

function lt_MUI_IconState_Duct:RegSplineCb()
  if self._bSplineCbReg then
    return
  end
  if not self:IsHorizontalDuct() then
    return
  end
  self._bSplineCbReg = true
  self.MapViewMgr.MapDuctMgr:RegisterSplineWidgetCreatedCallback(self.TagInfo.TagSign, self, self.OnSplineCreated)
end

function lt_MUI_IconState_Duct:UnRegSplineCb()
  if not self._bSplineCbReg then
    return
  end
  self._bSplineCbReg = false
  if self.MapViewMgr and self.MapViewMgr.MapDuctMgr and self.MapViewMgr.MapDuctMgr.UnRegisterSplineWidgetCreatedCallback then
    self.MapViewMgr.MapDuctMgr:UnRegisterSplineWidgetCreatedCallback(self.TagInfo.TagSign)
  end
end

function lt_MUI_IconState_Duct:OnSplineCreated(TagSign, SplineWidget)
  if not self.TagInfo then
    return
  end
  if TagSign ~= self.TagInfo.TagSign then
    return
  end
  self._bSplineCbReg = false
  if self.MapViewMgr and self.MapViewMgr.MapDuctMgr and self.MapViewMgr.MapDuctMgr.UnRegisterSplineWidgetCreatedCallback then
    self.MapViewMgr.MapDuctMgr:UnRegisterSplineWidgetCreatedCallback(TagSign)
  end
  self:RefreshDuctMatParams()
end

function lt_MUI_IconState_Duct:RefreshDuctMatParams()
  if not self:IsHorizontalDuct() then
    return
  end
  local MatDyn = self:GetSplineMatDyn()
  if not MatDyn then
    return
  end
  local DuctState = _SP.DataManager.DataEnumTypeConfig.DuctState
  local bUnlocked = false
  if self.DuctModule and self.DuctModule.GetDuctLockState then
    bUnlocked = self.DuctModule:GetDuctLockState(self.TagInfo.TagID) == DuctState.Unlocked
  end
  local State
  if bUnlocked then
    State = 0
    local Color = self.MapViewMgr.MapSys.DuctUnlockColor
    MatDyn:SetVectorParameterValue("FinalColorTint", Color)
  else
    State = 1
    local Color = self.MapViewMgr.MapSys.DuctLockColor
    MatDyn:SetVectorParameterValue("FinalColorTint", Color)
  end
  MatDyn:SetScalarParameterValue("Desaturation", State)
end

function lt_MUI_IconState_Duct:RefreshDuctIconID()
  if not (self.Widget and self.Widget.MiniMap_Icon) or not self.DuctModule then
    return
  end
  local IconID
  if self.bSelected and self:IsHorizontalDuct() then
    IconID = SELECTED_ICON_ID
  else
    IconID = self.DuctModule:GetDuctIconID(self.TagInfo.TagID)
  end
  self:SetAndLoadIcon(self.Widget.MiniMap_Icon, IconID)
end

function lt_MUI_IconState_Duct:RefreshDuctVisual()
  self:RefreshDuctIconID()
  self:RefreshDuctMatParams()
end

function lt_MUI_IconState_Duct:OnDuctStateChange(DuctID)
  if DuctID ~= self.TagInfo.TagID then
    return
  end
  self:RefreshDuctVisual()
end

function lt_MUI_IconState_Duct:OnDestroy()
  self:UnRegSplineCb()
  if self.DuctModule and self.BindID_DuctStateChange then
    self.DuctModule:UnregisterDuctStateChange(self.BindID_DuctStateChange)
    self.BindID_DuctStateChange = nil
  end
  if self.TagInfo.TagType == DuctHorEnum then
    self.MapViewMgr.MapDuctMgr:OnRemoveDuct(self.TagInfo)
  end
end

function lt_MUI_IconState_Duct:OnIconStartPlayOut()
  if self.TagInfo.TagType == DuctHorEnum then
    self.MapViewMgr.MapDuctMgr:OnRemoveDuct(self.TagInfo)
  end
end

function lt_MUI_IconState_Duct:OnIconSelected()
  self.bSelected = true
  self:RefreshDuctVisual()
end

function lt_MUI_IconState_Duct:OnIconUnSelected()
  self.bSelected = false
  self:RefreshDuctVisual()
end

return lt_MUI_IconState_Duct
