local c_UMG_PhotoUI_Select = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_PhotoUI_Select:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CanvasPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TrackBox_SelectArrow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TrackBox_SelectArrow_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TrackBox_SelectArrow_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TrackBox_SelectArrow_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Select_Arrow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Select_Arrow_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select_Arrow_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Select_Arrow_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Select_Arrow_SizeBox_Root_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select_Arrow_SizeBox_Root_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select_Arrow_SizeBox_Root_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Select_Arrow_SizeBox_Root_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Select_Arrow_SizeBox_Root_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Select_Arrow_SizeBox_Root_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  self.PhotoModule = self.ParentSubModule:GetOtherSubModule("PhotoModule")
  if self.PhotoModule then
    self.SelectPhotoCharacterChangedDelegateID = self.PhotoModule:RegisterOnSelectPhotoCharacterChanged(self, self.OnSelectPhotoCharacterChanged)
  else
    _SP.Logger.LogWarn("c_UMG_PhotoUI_Select:OnInitialize PhotoModule is nil")
  end
  self.SelectFramePivot = UE.FVector2D(0.5, 0.5)
  self.SelectFrameZeroOffset = UE.FVector2D(0, 0)
  self.SelectFrameTrackID = nil
  self.SelectFrameLinkID = nil
  self.SelectFrameHandleID = nil
  self:ResetSelectFrameLayoutCache()
end

function c_UMG_PhotoUI_Select:OnUnInitialize()
  self:DetachSelectFrame()
  self.SelectFrameTrackID = nil
  if self.PhotoModule and self.SelectPhotoCharacterChangedDelegateID then
    self.PhotoModule:UnRegisterOnSelectPhotoCharacterChanged(self.SelectPhotoCharacterChangedDelegateID)
    self.SelectPhotoCharacterChangedDelegateID = nil
  end
end

function c_UMG_PhotoUI_Select:OnShow()
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
  self:RefreshSelectFrameTarget()
end

function c_UMG_PhotoUI_Select:OnHidden()
  if self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
  self:DetachSelectFrame()
end

function c_UMG_PhotoUI_Select:OnFastCoreTick()
  if not self.SelectFrameHandleID then
    return
  end
  self:UpdateSelectFrameSize()
end

function c_UMG_PhotoUI_Select:OnSelectPhotoCharacterChanged(preCharacterID, curCharacterID)
  self:RefreshSelectFrameTarget()
end

function c_UMG_PhotoUI_Select:ResetSelectFrameLayoutCache()
  self.SelectFrameWidth = -1
  self.SelectFrameHeight = -1
  self.SelectFramePivotX = -1
  self.SelectFramePivotY = -1
end

function c_UMG_PhotoUI_Select:EnsureSelectFrameTrack()
  if self.SelectFrameTrackID then
    return true
  end
  local TrackBox = self.WidgetBP.TrackBox_SelectArrow
  local FrameWidget = self.WidgetBP.UMG_Select_Arrow
  if not TrackBox or not FrameWidget then
    _SP.Logger.LogError("c_UMG_PhotoUI_Select:_EnsureSelectFrameTrack TrackBox_SelectArrow or UMG_Select_Arrow is nil")
    return false
  end
  local TrackID = TrackBox:AddTrackByWidget_CPP(FrameWidget, 0, 0, 0, 0.5, 0.5, 0, 0, 0, false, true)
  if not TrackID or TrackID < 0 then
    _SP.Logger.LogError("c_UMG_PhotoUI_Select:_EnsureSelectFrameTrack AddTrackByWidget failed")
    return false
  end
  self.SelectFrameTrackID = TrackID
  return true
end

function c_UMG_PhotoUI_Select:RefreshSelectFrameTarget()
  if not self.PhotoModule then
    return
  end
  local HandleID = self.PhotoModule:GetSelectPhotoCharacterHandleID()
  if not HandleID then
    self:DetachSelectFrame()
    return
  end
  if not self:EnsureSelectFrameTrack() then
    return
  end
  if HandleID ~= self.SelectFrameHandleID then
    self:UnlinkSelectFrame()
    self.SelectFrameHandleID = HandleID
    self:ResetSelectFrameLayoutCache()
    self:TryLinkSelectFrame()
  end
  self:UpdateSelectFrameSize()
end

function c_UMG_PhotoUI_Select:TryLinkSelectFrame()
  if not (not self.SelectFrameLinkID and self.SelectFrameHandleID) or not self.SelectFrameTrackID then
    return
  end
  local TrackBox = self.WidgetBP.TrackBox_SelectArrow
  if not TrackBox then
    _SP.Logger.LogError("c_UMG_PhotoUI_Select:_TryLinkSelectFrame TrackBox_SelectArrow is nil")
    return
  end
  local LinkID = TrackBox:SetTrackToActor(self.SelectFrameTrackID, UE.ESPActorType.e_at_PresentalRole, self.SelectFrameHandleID, "")
  if LinkID and LinkID > 0 then
    _SP.AudioUtil.PlayAudioAt2DAsync(14005, "c_UMG_PhotoUI_Select:SelectCharacter")
    self.SelectFrameLinkID = LinkID
    _SP.Logger.LogWithGFrameNumber("c_UMG_PhotoUI_Select:_TryLinkSelectFrame HandleID : %d", self.SelectFrameHandleID)
  else
    _SP.Logger.LogWarn("c_UMG_PhotoUI_Select:_TryLinkSelectFrame SetTrackToActor failed, HandleID : %d", self.SelectFrameHandleID)
  end
end

function c_UMG_PhotoUI_Select:UnlinkSelectFrame()
  if self.SelectFrameLinkID then
    local TrackBox = self.WidgetBP and self.WidgetBP.TrackBox_SelectArrow
    if TrackBox then
      TrackBox:ClearTrackToActor(self.SelectFrameLinkID)
    end
    self.SelectFrameLinkID = nil
  end
  self.SelectFrameHandleID = nil
end

function c_UMG_PhotoUI_Select:SetSelectFrameShown(bShow)
  self.WidgetBinding.UMG_Select_Arrow_Visibility = bShow and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.Collapsed
end

function c_UMG_PhotoUI_Select:UpdateSelectFrameSize()
  if not self.PhotoModule then
    return
  end
  if not self.SelectFrameLinkID then
    self:TryLinkSelectFrame()
  end
  local bValid, Width, Height, PivotX, PivotY = self.PhotoModule:GetSelectPhotoCharacterScreenRect()
  if not bValid or not self.SelectFrameLinkID then
    self:SetSelectFrameShown(false)
    return
  end
  local Config = self.ParentSubModule.SubModuleConfig.SelectFrameConfig
  local PadX = Width * Config.PaddingRatioX
  local PadTop = Height * Config.PaddingRatioTop
  local PadBottom = Height * Config.PaddingRatioBottom
  local PaddedWidth = Width + PadX * 2
  local PaddedHeight = Height + PadTop + PadBottom
  local MinScale = math.max(1, Config.MinWidth / PaddedWidth, Config.MinHeight / PaddedHeight)
  local FrameWidth = PaddedWidth * MinScale
  local FrameHeight = PaddedHeight * MinScale
  local FramePivotX = (PivotX * Width + PadX + (FrameWidth - PaddedWidth) * 0.5) / FrameWidth
  local FramePivotY = (PivotY * Height + PadTop + (FrameHeight - PaddedHeight) * 0.5) / FrameHeight
  if math.abs(FrameWidth - self.SelectFrameWidth) > Config.SizeEpsilon then
    self.SelectFrameWidth = FrameWidth
    self.WidgetBinding.UMG_Select_Arrow_SizeBox_Root_WidthOverride = FrameWidth
  end
  if math.abs(FrameHeight - self.SelectFrameHeight) > Config.SizeEpsilon then
    self.SelectFrameHeight = FrameHeight
    self.WidgetBinding.UMG_Select_Arrow_SizeBox_Root_HeightOverride = FrameHeight
  end
  if math.abs(FramePivotX - self.SelectFramePivotX) > Config.PivotEpsilon or math.abs(FramePivotY - self.SelectFramePivotY) > Config.PivotEpsilon then
    self.SelectFramePivotX = FramePivotX
    self.SelectFramePivotY = FramePivotY
    self.SelectFramePivot.X = FramePivotX
    self.SelectFramePivot.Y = FramePivotY
    self.WidgetBP.TrackBox_SelectArrow:UpdateLayoutById(self.SelectFrameTrackID, self.SelectFramePivot, self.SelectFrameZeroOffset, 0, false)
  end
  self:SetSelectFrameShown(true)
  if Config.bDebug then
    _SP.Logger.LogWithGFrameNumber("c_UMG_PhotoUI_Select:_UpdateSelectFrameSize Rect(%.1f, %.1f) Frame(%.1f, %.1f) Pivot(%.3f, %.3f)", Width, Height, FrameWidth, FrameHeight, FramePivotX, FramePivotY)
  end
end

function c_UMG_PhotoUI_Select:DetachSelectFrame()
  self:UnlinkSelectFrame()
  self:SetSelectFrameShown(false)
end

return c_UMG_PhotoUI_Select
