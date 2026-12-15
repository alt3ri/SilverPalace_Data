local c_UMG_BW_IIUI_ViewPhoto = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_IIUI_ViewPhoto:OnInitialize()
  self.InspectItemUISystem = self.ParentSubModule.SubSystems.InspectItemUISystem
  self.bOnClose = false
  self.ClueList = {}
  self.CluePanel_Lua = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_InspectItemUI/Controller/EntryController/lt_BW_IIUI_Controller_CluePanel").New(self.WidgetBP.ClueList, self)
end

function c_UMG_BW_IIUI_ViewPhoto:OnUnInitialize()
  if self.CluePanel_Lua then
    self.CluePanel_Lua:OnDestruct()
    self.CluePanel_Lua = nil
  end
end

function c_UMG_BW_IIUI_ViewPhoto:OnShow()
  self.OnClueStateChangeHandle = self.InspectItemUISystem.OnClueStateChangeMultiDelegate:Register(self, self.OnClueStateChange)
end

function c_UMG_BW_IIUI_ViewPhoto:OnHidden()
  if self.OnClueStateChangeHandle then
    self.InspectItemUISystem.OnClueStateChangeMultiDelegate:UnRegister(self.OnClueStateChangeHandle)
    self.OnClueStateChangeHandle = nil
  end
end

function c_UMG_BW_IIUI_ViewPhoto:Open(ClueList)
  self.bOnClose = false
  self.ClueList = ClueList
  self.CluePanel_Lua:SetClueList(ClueList)
  self:AddOperation()
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_BW_IIUI_ViewPhoto:Close()
  self:RemoveOperation()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_BW_IIUI_ViewPhoto:OnClueStateChange(ClueID)
  for _, Clue in ipairs(self.ClueList) do
    if Clue.ID == ClueID then
      self.InspectItemUISystem:OnClueCollectedAnimationEnd(ClueID)
      break
    end
  end
end

function c_UMG_BW_IIUI_ViewPhoto:AddOperation()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_BW_IIUI_ViewPhoto:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local OverlaySlot = self.WidgetBP.Overlay_Operation:AddChild(Controller.WidgetBP)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  local OperationList = {
    {DescID = 1080100030, NeedHold = false}
  }
  local OperationList2 = {
    {DescID = 1080100010, NeedHold = false},
    {DescID = 1080100011, NeedHold = false}
  }
  Controller:SetOperationOnKeyboard(OperationList)
  Controller:SetOperationOnGamepad(OperationList2)
end

function c_UMG_BW_IIUI_ViewPhoto:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

function c_UMG_BW_IIUI_ViewPhoto:Button_Close_OnButtonClicked()
  if not self.bOnClose then
    self.bOnClose = true
    self.InspectItemUISystem:TryExitCurScene()
  end
end

return c_UMG_BW_IIUI_ViewPhoto
