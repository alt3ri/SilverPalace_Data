local c_UMG_NavigationTrack_Default = _SP.MakeClass("Module/CommonSubModule/SubModule_NavigationTrack/Controller/c_UMG_NavigationTrack_Base")
local SP_UILib = UE.USPUIFunctionLibrary

function c_UMG_NavigationTrack_Default:OnInitialize()
  local NavSubModule = _SP.ModuleManager.CurrentModule.SubModules.NavigationSubModule
  if NavSubModule then
    self.NavSys = NavSubModule:GetSubModuleSystem("Navigation")
  end
  self.NavigationTrackManager = self.ParentSubModule:GetSubModuleSystem("NavigationTrackManager")
  self.NavigationUISystem = self.ParentSubModule:GetSubModuleSystem("NavigationUISystem")
  self.bRelateNPCAnimPlayed = false
  self:RegisterTick()
  if self.WidgetBP.RootPanel then
    self.WidgetBP.RootPanel:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local NavPoint = NavSubModule:GetNavPointInfo(self.NavType, self.PointID)
  if NavPoint then
    local NavTypeInfo
    if self.NavSys then
      NavTypeInfo = self.NavSys:GetNavTypeConfigByNavType(self.NavType)
    end
    if nil == NavTypeInfo then
      _SP.Logger.LogError("self.NavSys:GetNavTypeConfigByNavType(self.NavType: %d) is nil !", self.NavType)
    else
      local TrackStateClass = self.ParentSubModule:GetTrackStateByTrackStateType(NavTypeInfo.StateType)
      if TrackStateClass then
        self.TrackState = TrackStateClass.New(self)
        self.TrackState:InitState()
      end
    end
  end
end

function c_UMG_NavigationTrack_Default:OnUnInitialize()
  if self.TrackState then
    self.TrackState:OnDestroy_Base()
    self.TrackState = nil
  end
  self:UnRegisterTick()
end

function c_UMG_NavigationTrack_Default:OnShow()
  if self.WidgetBP then
    if self.WidgetBP.Navigation_In then
      _SP.Logger.LogWithGFrameNumber("---Linc--- c_UMG_NavigationTrack_Default:OnShow --- PlayAnimation ---")
      self:PlayAnimation("Navigation_In")
    end
    if self.WidgetBP.TextBlock_TrackDistance_Decs then
      self.WidgetBP.TextBlock_TrackDistance_Decs:SetText("m")
    end
  end
end

function c_UMG_NavigationTrack_Default:OnHidden()
end

function c_UMG_NavigationTrack_Default:OnTick(DeltaTime)
  self:RefreshDisplay()
end

function c_UMG_NavigationTrack_Default:RefreshDisplay()
  if not self.NavSys then
    local NavSubModule = _SP.ModuleManager.CurrentModule.SubModules.NavigationSubModule
    if NavSubModule then
      self.NavSys = NavSubModule:GetSubModuleSystem("Navigation")
    end
    return
  end
  if self.WidgetBP then
    self.PointInfo = self.NavSys:GetNavPointInfo(self.NavType, self.PointID)
    if self.PointInfo then
      if self.NavigationTrackManager then
        if self.PointInfo.bRelateNPC and not self.bRelateNPCAnimPlayed then
          self:PlayAnimation("Navigation_In")
          self.bRelateNPCAnimPlayed = true
        end
        self.NavigationTrackManager:OnNavigationUpdateWorldLocationByControllerId(self.ControllerID, self.PointInfo.UIWorldLocation.X, self.PointInfo.UIWorldLocation.Y, self.PointInfo.UIWorldLocation.Z)
      end
      if not self.PointInfo.bShowArrow then
        SP_UILib.SetRenderTransformAngle(self.WidgetBP.NavPoint, self.PointInfo.UIAngle)
        self.WidgetBP.CanvasPanel_Arrow:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
      if self.WidgetBP.TextBlock_TrackDistance_Default and self.WidgetBP.TextBlock_TrackDistance_Decs then
        if self.WidgetBP.bInEllipse then
          self.WidgetBP.TextBlock_TrackDistance_Default:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
          self.WidgetBP.TextBlock_TrackDistance_Decs:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
        else
          self.WidgetBP.TextBlock_TrackDistance_Default:SetVisibility(UE.ESlateVisibility.Collapsed)
          self.WidgetBP.TextBlock_TrackDistance_Decs:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
      end
    end
  end
end

return c_UMG_NavigationTrack_Default
