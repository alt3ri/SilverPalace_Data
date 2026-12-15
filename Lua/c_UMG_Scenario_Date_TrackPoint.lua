local c_UMG_Scenario_Date_TrackPoint = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Scenario_Date_TrackPoint:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  _SP.Logger.Log("c_UMG_Scenario_Date_TrackPoint:OnInitialize")
end

function c_UMG_Scenario_Date_TrackPoint:OnUnInitialize()
  _SP.Logger.Log("c_UMG_Scenario_Date_TrackPoint:OnUnInitialize")
  if self.ParentCrosshairPanel and self.ParentCrosshairPanel.ClearPendingTrackPointInteraction then
    self.ParentCrosshairPanel:ClearPendingTrackPointInteraction(self.TrackID, self.InteractionID)
  end
  self.TrackID = nil
  self.TrackPointParam = nil
  self.InteractionID = nil
  self.NodeID = nil
  self.IsExitNode = nil
  self.RandomGroupID = nil
  self.HideArrow = nil
  self.ParentCrosshairPanel = nil
end

function c_UMG_Scenario_Date_TrackPoint:SetWidgetBP(InWidgetBP, InTrackID, InTrackPointParam)
  _SP.Logger.Log("c_UMG_Scenario_Date_TrackPoint:SetWidgetBP TrackID: %d", InTrackID)
  self.TrackID = InTrackID
  self.TrackPointParam = InTrackPointParam
  self.InteractionID = InTrackPointParam and InTrackPointParam.InteractionID or nil
  self.NodeID = InTrackPointParam and tonumber(InTrackPointParam.NodeID) or nil
  self.IsExitNode = InTrackPointParam and InTrackPointParam.IsExitNode or nil
  self.RandomGroupID = InTrackPointParam and InTrackPointParam.RandomGroupID or nil
  self.HideArrow = InTrackPointParam and InTrackPointParam.HideArrow or nil
  self.ParentCrosshairPanel = InTrackPointParam and InTrackPointParam.ParentCrosshairPanel or nil
end

function c_UMG_Scenario_Date_TrackPoint:OnShow()
  _SP.Logger.Log("c_UMG_Scenario_Date_TrackPoint:OnShow")
  if self.WidgetBP and self.WidgetBP.Panel_Track and self.WidgetBP.Panel_Exit then
    if self.IsExitNode == "1" then
      self.WidgetBP.Panel_Track:SetVisibility(UE.ESlateVisibility.Hidden)
      self.WidgetBP.Panel_Exit:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self.WidgetBP.Panel_Track:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.Panel_Exit:SetVisibility(UE.ESlateVisibility.Hidden)
    end
  end
  if self.WidgetBP and self.WidgetBP.Overlay_Arrow then
    if "1" == tostring(self.HideArrow) then
      self.WidgetBP.Overlay_Arrow:SetVisibility(UE.ESlateVisibility.Hidden)
    else
      self.WidgetBP.Overlay_Arrow:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
  if self.WidgetBP and self.WidgetBP.Common_In then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Common_In)
  end
end

function c_UMG_Scenario_Date_TrackPoint:OnHidden()
  _SP.Logger.Log("c_UMG_Scenario_Date_TrackPoint:OnHidden")
end

function c_UMG_Scenario_Date_TrackPoint:SetGamepadHovered(bHovered)
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    return
  end
  local HoveredAnimationName = self.IsExitNode == "1" and "Hovered_Exit" or "Hovered"
  local HoveredAnimation = self.WidgetBP[HoveredAnimationName]
  if not HoveredAnimation then
    _SP.Logger.LogWarn("c_UMG_Scenario_Date_TrackPoint:SetGamepadHovered animation is nil, " .. "Animation: %s, TrackID: %s, IsExitNode: %s", HoveredAnimationName, tostring(self.TrackID), tostring(self.IsExitNode))
    return
  end
  if bHovered then
    self.WidgetBP:PlayAnimation(HoveredAnimation)
  else
    self.WidgetBP:PlayAnimationReverse(HoveredAnimation)
  end
end

function c_UMG_Scenario_Date_TrackPoint:PlayGamepadPressed()
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    return
  end
  local PressedAnimationName = self.IsExitNode == "1" and "Pressed_Exit" or "Pressed"
  local PressedAnimation = self.WidgetBP[PressedAnimationName]
  if not PressedAnimation then
    _SP.Logger.LogWarn("c_UMG_Scenario_Date_TrackPoint:PlayGamepadPressed animation is nil, " .. "Animation: %s, TrackID: %s, IsExitNode: %s", PressedAnimationName, tostring(self.TrackID), tostring(self.IsExitNode))
    return
  end
  self.WidgetBP:PlayAnimation(PressedAnimation)
end

function c_UMG_Scenario_Date_TrackPoint:OnHide_ControllerBase()
  local BToHide = self.bIsShow == true
  if BToHide then
    self.bIsShow = false
    _SP.UIManager:OnWidgetClosed(self.ControllerID, self.bExitFromKey)
    self:OnHidden()
    self:CallSubControllerFunction("OnHide_ControllerBase")
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
    local World = self.WidgetBP and self.WidgetBP:GetWorld() or nil
    local Wap = _SP.UIManager and _SP.UIManager.WidgetAnimationPlayer
    self:StopAnimation("Common_In")
    self:StopAnimation("Common_Loop")
    if nil ~= Wap then
      Wap:StopStateAnimationOnDescendantUserWidgets(World, self.WidgetBP, "Common_In")
      Wap:StopStateAnimationOnDescendantUserWidgets(World, self.WidgetBP, "Common_Loop")
    end
    self.CurrentInAnimationPlayState = "None"
    self:Common_Out_OnAnimationEnd()
  end
end

function c_UMG_Scenario_Date_TrackPoint:BindEvent_Btn_Interaction_OnPressed()
  _SP.Logger.Log("c_UMG_Scenario_Date_TrackPoint:BindEvent_Btn_Interaction_OnPressed")
  if not self.WidgetBP or self.WidgetBP:IsValid() then
  end
end

function c_UMG_Scenario_Date_TrackPoint:BindEvent_Btn_Interaction_OnReleased()
  _SP.Logger.Log("c_UMG_Scenario_Date_TrackPoint:BindEvent_Btn_Interaction_OnReleased TrackID: %s, InteractionID: %s", tostring(self.TrackID), tostring(self.InteractionID))
  if not self.WidgetBP or not self.WidgetBP:IsValid() then
    _SP.Logger.Log("c_UMG_Scenario_Date_TrackPoint:BindEvent_Btn_Interaction_OnReleased WidgetBP is invalid")
    return
  end
  if not self.ParentCrosshairPanel then
    _SP.Logger.LogError("c_UMG_Scenario_Date_TrackPoint:BindEvent_Btn_Interaction_OnReleased ParentCrosshairPanel is nil")
    return
  end
  _SP.AudioUtil.PlayAudioAt2DSync(14005)
  self.ParentCrosshairPanel:DeferTrackPointInteraction(self.InteractionID, {
    TrackID = self.TrackID,
    InteractionID = self.InteractionID
  })
end

return c_UMG_Scenario_Date_TrackPoint
