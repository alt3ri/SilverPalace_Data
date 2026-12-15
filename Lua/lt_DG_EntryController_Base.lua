local lt_DG_EntryController_Base = {}

function lt_DG_EntryController_Base:OnConstruct(ParentController, ...)
  self.ParentController = ParentController
  self.ViewModel = ParentController.ViewModel
  self.ControllerID = ParentController.ControllerID
  self:OnConstruct_Extend(...)
end

function lt_DG_EntryController_Base:OnDestruct()
  self:UnBindDelegate()
  self:OnDestruct_Extend()
end

function lt_DG_EntryController_Base:SetWidgetBP(WidgetBP)
  self:UnBindDelegate()
  self.WidgetBP = WidgetBP
  if self.WidgetBP then
    self:BindDelegate()
    self:InitView()
  end
end

function lt_DG_EntryController_Base:BindDelegate()
end

function lt_DG_EntryController_Base:UnBindDelegate()
end

function lt_DG_EntryController_Base:InitView()
end

function lt_DG_EntryController_Base:OnConstruct_Extend(...)
end

function lt_DG_EntryController_Base:OnDestruct_Extend()
end

return lt_DG_EntryController_Base
