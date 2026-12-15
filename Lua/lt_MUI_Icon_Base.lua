local lt_MUI_Icon_Base = {}
local TimerType = {In = 1, Out = 2}
local BigMapEnum = _SP.DataManager.DataEnumTypeConfig.MapType.BigMap
local MiniMapEnum = _SP.DataManager.DataEnumTypeConfig.MapType.MiniMap
local BattleRadarEnum = _SP.DataManager.DataEnumTypeConfig.MapType.BattleRadar
local SPUILib = UE.USPUIFunctionLibrary

function lt_MUI_Icon_Base:OnConstruct(MapViewMgr, TagType, TagInfoWrap)
  self.IsValid = false
  self.TagType = TagType
  self.TagInfoWrap = TagInfoWrap
  self.TagInfo = TagInfoWrap.TagInfo
  self.TagID = self.TagInfo.TagID
  self.MapViewMgr = MapViewMgr
  self.MapType = MapViewMgr.MapType
  self.MapSys = MapViewMgr.MapSys
  self.WidgetParent = nil
  self.AccTime = 0
  self.AnimDuration = nil
  self.TimerType = nil
  self.bOut = nil
end

function lt_MUI_Icon_Base:InitWidget(bIsTrack, bNeedAnim)
end

function lt_MUI_Icon_Base:RefreshWidget(bIsTrack)
end

function lt_MUI_Icon_Base:AddToParent(Parent)
  self.WidgetParent = Parent
  local OrderWeight = self.MapSys:GetOrderByTagType(self.TagType)
  Parent:AddTagChildWidget(self.Widget)
  SPUILib.SetCanvasSlotZOrder(self.Widget, OrderWeight)
  UE.USPUIFunctionLibrary.SetCanvasSlotPosition(self.Widget, self.TagInfoWrap.MapPosX, self.TagInfoWrap.MapPosY)
  UE.USPUIFunctionLibrary.SetCanvasSlotAlignment(self.Widget, 0.5, 0.5)
  UE.USPUIFunctionLibrary.SetCanvasSlotAutoSize(self.Widget, true)
end

function lt_MUI_Icon_Base:RemoveFromParent()
  if self.WidgetParent then
    self.WidgetParent:RemoveTagChildWidget(self.Widget)
  else
    _SP.Logger.LogError("lt_MUI_Icon_Base:RemoveFromParent WidgetParent is nil, TagType: %q", self.TagType)
  end
end

function lt_MUI_Icon_Base:OnDestroy()
end

function lt_MUI_Icon_Base:OnIconSelected()
end

function lt_MUI_Icon_Base:OnIconUnSelected()
end

function lt_MUI_Icon_Base:GetIconImage()
  if not self.Widget or not self.Widget.MiniMap_Icon then
    return nil
  end
  return self.Widget.MiniMap_Icon
end

function lt_MUI_Icon_Base:TryCreateWidget(PoolHandle)
  if not self.Handle then
    self.Handle = PoolHandle
  end
  local Widget = PoolHandle:Pick(self.MapViewMgr.MapUIModule, nil)
  if not Widget and not self.bCreatingWidget then
    _SP.UIManager:ExpandUIPoolAsync(PoolHandle, 1, self.MapViewMgr, self.MapViewMgr.OnPoolExpansion)
    self.bCreatingWidget = true
  end
  return Widget
end

function lt_MUI_Icon_Base:OnPlayOutEnd()
  self:ClearAnimTick()
  if self.Widget then
    SPUILib.SetWidgetVisibility(self.Widget, UE.ESlateVisibility.Collapsed)
    self:RemoveFromParent()
    self.Handle:Push(self.Widget)
    self:OnDestroy()
  end
  self.MapViewMgr.TagWrapReleasePendingMap[self.TagInfoWrap] = true
end

function lt_MUI_Icon_Base:OnPlayInEnd()
  self:ClearAnimTick()
end

function lt_MUI_Icon_Base:ClearAnimTick()
  if self.AnimDuration then
    self.AccTime = 0
    self.AnimDuration = nil
    self:UnRegisterTickEvent()
    self.TimerType = nil
  end
end

function lt_MUI_Icon_Base:RegisterTickEvent()
  if not self.BindIDTick then
    self.BindIDTick = true
    self.MapViewMgr.TickQueue:add(self, true)
  end
end

function lt_MUI_Icon_Base:UnRegisterTickEvent()
  if self.BindIDTick then
    self.MapViewMgr.TickQueue:remove(self)
    self.BindIDTick = nil
  end
end

function lt_MUI_Icon_Base:PlayIn(bNeedAnim)
  if self.MapType ~= BigMapEnum then
    if self.Widget.Tag_Reset then
      self.Widget:StopAnimation(self.Widget.Tag_Out)
      self.Widget:PlayAnimation(self.Widget.Tag_Reset)
    end
    return
  end
  if not bNeedAnim then
    if self.Widget.Tag_Reset then
      self.Widget:StopAnimation(self.Widget.Tag_Out)
      self.Widget:PlayAnimation(self.Widget.Tag_Reset)
    end
    return
  end
  if self.AnimDuration then
    if self.TimerType == TimerType.Out then
      self.Widget:StopAnimation(self.Widget.Tag_Out)
      self:ClearAnimTick()
    else
      return
    end
  end
  if self.Widget.Tag_In then
    self.TimerType = TimerType.In
    self.AccTime = 0
    self.AnimDuration = self.Widget.Tag_In:GetEndTime()
    self.Widget:PlayAnimation(self.Widget.Tag_In)
    self:RegisterTickEvent()
  else
    self:OnPlayInEnd()
  end
end

function lt_MUI_Icon_Base:PlayOut(bNeedAnim)
  if self.bOut then
    return
  end
  self.bOut = true
  if self.AnimDuration then
    if self.TimerType == TimerType.In then
      self.Widget:StopAnimation(self.Widget.Tag_In)
      self:ClearAnimTick()
    else
      return
    end
  end
  self:OnStartPlayOut()
  if bNeedAnim and self.MapType == BigMapEnum and self.Widget and self.Widget.Tag_Out then
    self.TimerType = TimerType.Out
    self.AccTime = 0
    self.AnimDuration = self.Widget.Tag_Out:GetEndTime() + 0.2
    self.Widget:PlayAnimation(self.Widget.Tag_Out)
    self:RegisterTickEvent()
  else
    self:OnPlayOutEnd()
  end
end

function lt_MUI_Icon_Base:OnTick(DeltaTime)
  if self.AnimDuration then
    if self.TagInfo then
      local MapPosX, MapPosY = self.MapViewMgr.MapStatus:PosWorldToMap(self.TagInfo.LocationX, self.TagInfo.LocationY)
      SPUILib.SetCanvasSlotPosition(self.Widget, MapPosX, MapPosY)
    end
    self.AccTime = self.AccTime + DeltaTime
    if self.AccTime >= self.AnimDuration then
      if self.TimerType == TimerType.In then
        self:OnPlayInEnd()
      else
        self:OnPlayOutEnd()
      end
    end
  end
end

function lt_MUI_Icon_Base:OnStartPlayOut()
end

return lt_MUI_Icon_Base
