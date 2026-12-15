local c_UMG_ViewTimeAnimPanelTest_Main = _SP.MakeClass("Module/MainModule_UnitTest/SM_UT_ViewTimeAnimPanelTest/ControllerBase/c_UMG_ViewTimeAnimPanelTest_Main_Base")
local LOG_PREFIX = "[ViewTimeAnimPanelTest]"

local function _log(msg, ...)
  _SP.Logger.LogWithGFrameNumber(LOG_PREFIX .. " " .. string.format(msg, ...))
end

function c_UMG_ViewTimeAnimPanelTest_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.DelegateHandles = {}
  self.ActiveTimelineID = nil
  self._PendingOccupancyCheck = false
  self.TestStats = {
    TimelineFinished = 0,
    AnimItemFinished = 0,
    ReservationReleased = 0
  }
end

function c_UMG_ViewTimeAnimPanelTest_Main:_AddDelegateHandle(Handle)
  if nil ~= Handle then
    self.DelegateHandles[#self.DelegateHandles + 1] = Handle
  end
end

function c_UMG_ViewTimeAnimPanelTest_Main:OnShow()
  self:_BindPanelDelegates()
  self:_RegisterAllowControls()
  self:_EnsureSourceWidget()
end

function c_UMG_ViewTimeAnimPanelTest_Main:OnHidden()
  self:_UnbindPanelDelegates()
end

function c_UMG_ViewTimeAnimPanelTest_Main:OnUnInitialize()
  self:_UnbindPanelDelegates()
end

function c_UMG_ViewTimeAnimPanelTest_Main:_GetMain()
  return self.WidgetBP and self.WidgetBP.ViewTimeAnimPanel_Main
end

function c_UMG_ViewTimeAnimPanelTest_Main:_GetSourceAllow()
  return self.WidgetBP and self.WidgetBP.AllowControl_Source
end

function c_UMG_ViewTimeAnimPanelTest_Main:_GetTargetAllow()
  return self.WidgetBP and self.WidgetBP.AllowControl_Target
end

function c_UMG_ViewTimeAnimPanelTest_Main:_GetFlyingItemWidget()
  return self.WidgetBP and self.WidgetBP.FlyingItem
end

function c_UMG_ViewTimeAnimPanelTest_Main:_RegisterAllowControls()
  local Main = self:_GetMain()
  if not Main then
    _log("WARN: ViewTimeAnimPanel_Main not found on WidgetBP")
    return
  end
  local Source = self:_GetSourceAllow()
  local Target = self:_GetTargetAllow()
  if Source then
    Source:RegisterWithMain(Main)
  end
  if Target then
    Target:RegisterWithMain(Main)
    self:_AddDelegateHandle(_SP.DelegateEntry:RegisterMulticastCPPDelegate(Target.OnReservationReleased, self, self._OnTargetReservationReleased))
  end
end

function c_UMG_ViewTimeAnimPanelTest_Main:_BindPanelDelegates()
  if #self.DelegateHandles > 0 then
    return
  end
  local Main = self:_GetMain()
  if not Main then
    return
  end
  self:_AddDelegateHandle(_SP.DelegateEntry:RegisterCPPDelegate_IntParam(Main.OnTimelineFinished, self, self._OnTimelineFinished))
  self:_AddDelegateHandle(_SP.DelegateEntry:RegisterCPPDelegate_IntParam(Main.OnAnimItemFinished, self, self._OnAnimItemFinished))
end

function c_UMG_ViewTimeAnimPanelTest_Main:_UnbindPanelDelegates()
  for _, Handle in ipairs(self.DelegateHandles) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.DelegateHandles = {}
end

function c_UMG_ViewTimeAnimPanelTest_Main:_EnsureSourceWidget()
  local Source = self:_GetSourceAllow()
  local Widget = self:_GetFlyingItemWidget()
  if Source and Widget and not Source:GetContentWidget() then
    Source:SetContentWidget(Widget)
  end
end

function c_UMG_ViewTimeAnimPanelTest_Main:_UpdateTargetUI()
  local Target = self:_GetTargetAllow()
  if not Target then
    return
  end
  if Target:IsReservedForAnimation() then
    _log("UpdateUI skipped: target reserved")
    return
  end
  _log("UpdateUI: target reservation clear, child=%s", tostring(Target:GetContentWidget() ~= nil))
end

function c_UMG_ViewTimeAnimPanelTest_Main:_OnTargetReservationReleased(DelegateID)
  self.TestStats.ReservationReleased = self.TestStats.ReservationReleased + 1
  _log("OnReservationReleased count=%d", self.TestStats.ReservationReleased)
  self:_UpdateTargetUI()
end

function c_UMG_ViewTimeAnimPanelTest_Main:_OnTimelineFinished(DelegateID, TimelineID)
  self.TestStats.TimelineFinished = self.TestStats.TimelineFinished + 1
  _log("OnTimelineFinished id=%d total=%d", TimelineID, self.TestStats.TimelineFinished)
  if self._PendingOccupancyCheck then
    self._PendingOccupancyCheck = false
    local Main = self:_GetMain()
    if Main then
      local FlyingCount = Main:GetFlyingWidgetCount()
      _log("OccupancyConflictTest: flying count=%d (expected 0)", FlyingCount)
    end
  end
end

function c_UMG_ViewTimeAnimPanelTest_Main:_OnAnimItemFinished(DelegateID, AnimItemID)
  self.TestStats.AnimItemFinished = self.TestStats.AnimItemFinished + 1
  _log("OnAnimItemFinished id=%d total=%d", AnimItemID, self.TestStats.AnimItemFinished)
end

function c_UMG_ViewTimeAnimPanelTest_Main:_PlayTimeline(BuilderFn)
  local Main = self:_GetMain()
  if not Main then
    return
  end
  local TimelineID = Main:RequestTimeline()
  self.ActiveTimelineID = TimelineID
  BuilderFn(Main, TimelineID)
  Main:PlayTimeline(TimelineID)
end

function c_UMG_ViewTimeAnimPanelTest_Main:BindEvent_Button_MoveTest_OnClicked()
  local Main = self:_GetMain()
  local Widget = self:_GetFlyingItemWidget()
  if not Main or not Widget then
    return
  end
  self:_EnsureSourceWidget()
  self:_PlayTimeline(function(M, TimelineID)
    local AnimID = M:CreateAnim_Move(Widget, UE.FVector2D(400, 300), 0.6, UE.EViewTimeAnimMoveSpace.ScreenAbsolute)
    M:AddToTimeline(TimelineID, AnimID)
  end)
end

function c_UMG_ViewTimeAnimPanelTest_Main:BindEvent_Button_MoveToContainerTest_OnClicked()
  local Main = self:_GetMain()
  local Widget = self:_GetFlyingItemWidget()
  local Source = self:_GetSourceAllow()
  local Target = self:_GetTargetAllow()
  if not (Main and Widget and Source) or not Target then
    return
  end
  self:_EnsureSourceWidget()
  _log("MoveToContainer: optimistic data move (reservation owned by CreateAnim_MoveToContainer)")
  self:_PlayTimeline(function(M, TimelineID)
    local AnimID = M:CreateAnim_MoveToContainer(Widget, Source, Target, 0.75)
    M:AddToTimeline(TimelineID, AnimID)
  end)
end

function c_UMG_ViewTimeAnimPanelTest_Main:BindEvent_Button_GroupTest_OnClicked()
  local Main = self:_GetMain()
  local Widget = self:_GetFlyingItemWidget()
  if not Main or not Widget then
    return
  end
  self:_EnsureSourceWidget()
  self:_PlayTimeline(function(M, TimelineID)
    local MoveID = M:CreateAnim_Move(Widget, UE.FVector2D(500, 350), 0.8, UE.EViewTimeAnimMoveSpace.ScreenAbsolute)
    local ScaleID = M:CreateAnim_RenderTransform(Widget, UE.FVector2D(1.5, 1.5), 0, 0.8)
    local GroupID = M:CreateAnim_Group()
    M:AddAnimToGroup(GroupID, MoveID)
    M:AddAnimToGroup(GroupID, ScaleID)
    M:AddToTimeline(TimelineID, GroupID)
  end)
end

function c_UMG_ViewTimeAnimPanelTest_Main:BindEvent_Button_FollowTest_OnClicked()
  local Main = self:_GetMain()
  local Widget = self:_GetFlyingItemWidget()
  local TargetWidget = self.WidgetBP and self.WidgetBP.FollowTargetMarker
  if not (Main and Widget) or not TargetWidget then
    return
  end
  self:_EnsureSourceWidget()
  self:_PlayTimeline(function(M, TimelineID)
    local AnimID = M:CreateAnim_Follow(Widget, TargetWidget, 1.0)
    M:AddToTimeline(TimelineID, AnimID)
  end)
end

function c_UMG_ViewTimeAnimPanelTest_Main:BindEvent_Button_ZeroDurationTest_OnClicked()
  local Main = self:_GetMain()
  local Widget = self:_GetFlyingItemWidget()
  if not Main or not Widget then
    return
  end
  self:_EnsureSourceWidget()
  self:_PlayTimeline(function(M, TimelineID)
    local AnimID = M:CreateAnim_Move(Widget, UE.FVector2D(200, 200), 0, UE.EViewTimeAnimMoveSpace.ScreenAbsolute)
    M:AddToTimeline(TimelineID, AnimID)
  end)
end

function c_UMG_ViewTimeAnimPanelTest_Main:BindEvent_Button_OccupancyConflictTest_OnClicked()
  local Main = self:_GetMain()
  local Widget = self:_GetFlyingItemWidget()
  local Source = self:_GetSourceAllow()
  local Target = self:_GetTargetAllow()
  local Blocker = self.WidgetBP and self.WidgetBP.OccupancyBlocker
  if not (Main and Widget and Source) or not Target then
    return
  end
  self:_EnsureSourceWidget()
  if Blocker then
    Target:SetContentWidget(Blocker)
  end
  _log("OccupancyConflictTest: target pre-filled (CreateAnim_MoveToContainer will reserve target)")
  self._PendingOccupancyCheck = true
  self:_PlayTimeline(function(M, TimelineID)
    local AnimID = M:CreateAnim_MoveToContainer(Widget, Source, Target, 0.5)
    M:AddToTimeline(TimelineID, AnimID)
  end)
end

function c_UMG_ViewTimeAnimPanelTest_Main:BindEvent_Button_ChainTest_OnClicked()
  local Main = self:_GetMain()
  local Widget = self:_GetFlyingItemWidget()
  if not Main or not Widget then
    return
  end
  self:_EnsureSourceWidget()
  self:_PlayTimeline(function(M, TimelineID)
    local A = M:CreateAnim_Move(Widget, UE.FVector2D(300, 200), 0.4, UE.EViewTimeAnimMoveSpace.ScreenAbsolute)
    local B = M:CreateAnim_Move(Widget, UE.FVector2D(600, 400), 0.4, UE.EViewTimeAnimMoveSpace.ScreenAbsolute)
    local C = M:CreateAnim_Move(Widget, UE.FVector2D(900, 300), 0.4, UE.EViewTimeAnimMoveSpace.ScreenAbsolute)
    M:AddToTimeline(TimelineID, A)
    M:AddToTimeline(TimelineID, B)
    M:AddToTimeline(TimelineID, C)
  end)
end

function c_UMG_ViewTimeAnimPanelTest_Main:BindEvent_Button_StopTimelineTest_OnClicked()
  local Main = self:_GetMain()
  if not Main or not self.ActiveTimelineID then
    return
  end
  Main:StopTimeline(self.ActiveTimelineID, UE.EViewTimeAnimStopMode.StopAndRevert)
  _log("StopTimeline invoked id=%d", self.ActiveTimelineID)
end

function c_UMG_ViewTimeAnimPanelTest_Main:BindEvent_Button_GroupStopTest_OnClicked()
  local Main = self:_GetMain()
  local Widget = self:_GetFlyingItemWidget()
  local Source = self:_GetSourceAllow()
  if not (Main and Widget) or not Source then
    return
  end
  self:_EnsureSourceWidget()
  self:_PlayTimeline(function(M, TimelineID)
    local MoveID = M:CreateAnim_Move(Widget, UE.FVector2D(500, 350), 0.8, UE.EViewTimeAnimMoveSpace.ScreenAbsolute)
    local ScaleID = M:CreateAnim_RenderTransform(Widget, UE.FVector2D(1.5, 1.5), 0, 0.8)
    local GroupID = M:CreateAnim_Group()
    M:AddAnimToGroup(GroupID, MoveID)
    M:AddAnimToGroup(GroupID, ScaleID)
    M:AddToTimeline(TimelineID, GroupID)
  end)
  Main:StopTimeline(self.ActiveTimelineID, UE.EViewTimeAnimStopMode.StopAndRevert)
  local ReturnedWidget = Source:GetContentWidget()
  _log("GroupStopTest: widget returned to source=%s", tostring(ReturnedWidget == Widget))
end

function c_UMG_ViewTimeAnimPanelTest_Main:BindEvent_Button_ReservationRejectTest_OnClicked()
  local Target = self:_GetTargetAllow()
  local Blocker = self.WidgetBP and self.WidgetBP.OccupancyBlocker
  if not Target or not Blocker then
    return
  end
  Target:SetReservedForAnimation(true)
  local bAccepted = Target:SetContentWidget(Blocker)
  _log("ReservationRejectTest: SetContentWidget while reserved returned %s (expected false)", tostring(bAccepted))
  Target:SetReservedForAnimation(false)
end

return c_UMG_ViewTimeAnimPanelTest_Main
