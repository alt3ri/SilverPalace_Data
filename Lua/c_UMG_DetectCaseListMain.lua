local c_UMG_DetectCaseListMain = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DetectCaseListMain:OnInitialize()
  self.DetectSystem = self.ParentSubModule.SubSystems.Detect
end

function c_UMG_DetectCaseListMain:OnShow()
  self:UpdateCaseList()
end

function c_UMG_DetectCaseListMain:OnHidden()
end

function c_UMG_DetectCaseListMain:Button_ClickedEvent1_OnButtonClicked()
  self.DetectSystem:SetCurrentCaseId(1)
  self.ViewModel:CloseWidget(self.WidgetName)
  self.ViewModel:OpenWidget("UMG_DetectCaseMain")
end

function c_UMG_DetectCaseListMain:Button_CloseAAA_OnButtonClicked()
  self.ViewModel:CloseWidget(self.WidgetName)
  self.ViewModel:OpenWidget("UMG_DetectCaseMain")
end

function c_UMG_DetectCaseListMain:Button_MainLine_OnButtonClicked()
  self.TabIndex = 0
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("UMG_DetectCaseListMain_TotalActiveIndex", 1)
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("UMG_DetectCaseListMain_MainLineActiveIndex", 0)
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("UMG_DetectCaseListMain_BranchLineActiveIndex", 0)
  self:UpdateCaseList()
end

function c_UMG_DetectCaseListMain:Button_BranchLine_OnButtonClicked()
  self.TabIndex = 1
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("UMG_DetectCaseListMain_TotalActiveIndex", 0)
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("UMG_DetectCaseListMain_MainLineActiveIndex", 1)
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("UMG_DetectCaseListMain_BranchLineActiveIndex", 0)
  self:UpdateCaseList()
end

function c_UMG_DetectCaseListMain:Button_Other_OnButtonClicked()
  self.TabIndex = 2
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("UMG_DetectCaseListMain_TotalActiveIndex", 0)
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("UMG_DetectCaseListMain_MainLineActiveIndex", 0)
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("UMG_DetectCaseListMain_BranchLineActiveIndex", 1)
  self:UpdateCaseList()
end

function c_UMG_DetectCaseListMain:Button_MainLine_OnButtonHovered()
  local widgetObj = self.ViewModel:GetWidgetBlueprintObject(self.WidgetName).Button_MainLine
  widgetObj:SetRenderScale(UE.FVector2D(1.1, 1.1))
end

function c_UMG_DetectCaseListMain:Button_BranchLine_OnButtonHovered()
  local widgetObj = self.ViewModel:GetWidgetBlueprintObject(self.WidgetName).Button_BranchLine
  widgetObj:SetRenderScale(UE.FVector2D(1.1, 1.1))
end

function c_UMG_DetectCaseListMain:Button_Other_OnButtonHovered()
  local widgetObj = self.ViewModel:GetWidgetBlueprintObject(self.WidgetName).Button_Other
  widgetObj:SetRenderScale(UE.FVector2D(1.1, 1.1))
end

function c_UMG_DetectCaseListMain:Button_MainLine_OnButtonUnhovered()
  local widgetObj = self.ViewModel:GetWidgetBlueprintObject(self.WidgetName).Button_MainLine
  widgetObj:SetRenderScale(UE.FVector2D(1.0, 1.0))
end

function c_UMG_DetectCaseListMain:Button_BranchLine_OnButtonUnhovered()
  local widgetObj = self.ViewModel:GetWidgetBlueprintObject(self.WidgetName).Button_BranchLine
  widgetObj:SetRenderScale(UE.FVector2D(1.0, 1.0))
end

function c_UMG_DetectCaseListMain:Button_Other_OnButtonUnhovered()
  local widgetObj = self.ViewModel:GetWidgetBlueprintObject(self.WidgetName).Button_Other
  widgetObj:SetRenderScale(UE.FVector2D(1.0, 1.0))
end

function c_UMG_DetectCaseListMain:GetWidgetByName(name)
  return self.ViewModel:GetWidgetBlueprintObject(self.WidgetName)[name]
end

function c_UMG_DetectCaseListMain:UpdateCaseList()
  local caseListFunc = {
    [0] = function()
      return true
    end,
    [1] = function(v)
      return 0 == v.Type
    end,
    [2] = function(v)
      return 1 == v.Type
    end
  }
  local tabIdx = self.TabIndex
  local caseList = self.DetectSystem:GetDetectCaseList(caseListFunc[tabIdx])
  local emptyText = self:GetWidgetByName("TextBlock_Empty")
  emptyText:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  for i = 1, 3 do
    local casePanel = self:GetWidgetByName("CanvasPanel_Case" .. i)
    if caseList[i] then
      local caseId = tonumber(caseList[i].ID)
      local finishCanvas = self:GetWidgetByName("CanvasPanel_Finished" .. i)
      local bFinished = self.DetectSystem:IsCaseCompleted(caseId)
      finishCanvas:SetVisibility(bFinished and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      emptyText:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    casePanel:SetVisibility(nil ~= caseList[i] and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
end

return c_UMG_DetectCaseListMain
