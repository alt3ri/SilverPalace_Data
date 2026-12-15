local lt_TrackState_Base = {}

function lt_TrackState_Base:OnConstruct(Controller)
  self.Controller = Controller
  self.WidgetBP = Controller.WidgetBP
  self.CurIconPath = nil
  self.CurDelegateID = nil
end

function lt_TrackState_Base:InitState()
end

function lt_TrackState_Base:OnDestroy()
end

function lt_TrackState_Base:LoadIcon()
end

function lt_TrackState_Base:OnDestroy_Base()
  if self.CurDelegateID then
    local IconLoader = self.Controller.ParentSubModule.IconLoader
    if IconLoader then
      IconLoader:ReleaseHandle(self.CurDelegateID)
      self.CurDelegateID = nil
    end
  end
  self:OnDestroy()
  self.Controller = nil
  self.WidgetBP = nil
end

function lt_TrackState_Base:LoadImage(Widget, IconPath)
  if self.CurIconPath == IconPath then
    return
  end
  local IconLoader = self.Controller.ParentSubModule.IconLoader
  if not IconLoader then
    _SP.Logger.LogWarn("lt_TrackState_Base:LoadImage IconLoader is nil")
    return
  end
  if self.CurDelegateID then
    IconLoader:ReleaseHandle(self.CurDelegateID)
    self.CurDelegateID = nil
  end
  self.CurIconPath = IconPath
  self.CurDelegateID = IconLoader:LoadIcon(IconPath, self, self.OnLoadImage, Widget)
end

function lt_TrackState_Base:OnLoadImage(IconObject, Widget)
  if self.WidgetBP == nil then
    return
  end
  if Widget and Widget:IsValid() then
    UE.USPUIFunctionLibrary.SetImageBrushFromTexture(Widget, IconObject, false)
  end
  if self.WidgetBP.RootPanel then
    self.WidgetBP.RootPanel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

return lt_TrackState_Base
