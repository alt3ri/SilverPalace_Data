local c_UMG_WP_GemHilbertActivatorCard_Slot = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_WP_GemHilbertActivatorCard_Slot:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Highlight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.CallBackHandles = {}
  self.OriginGemController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.GemItem01)
  self.SecondGemController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.GemItem02)
  self.FinalGemController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.GemItem03)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.GemItem01, 1)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.GemItem02, 1)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.GemItem03, 1)
  self.OriginGemController:RegistBtnClick(self, self.OnGemItemClick)
  self.SecondGemController:RegistBtnClick(self, self.OnGemItemClick)
  self.FinalGemController:RegistBtnClick(self, self.OnFinalGemItemClick)
end

function c_UMG_WP_GemHilbertActivatorCard_Slot:SetGemByCombinationData(GemChainEdgeViewData)
  if not GemChainEdgeViewData then
    _SP.Logger.LogError("c_UMG_WP_GemHilbertActivatorCard_Slot:SetGemByCombinationData GemChainEdgeViewData is nil pls check")
    return
  end
  self.GemChainEdgeViewData = GemChainEdgeViewData
  local EdgeType = GemChainEdgeViewData.EdgeType
  local IsMerge = "Merge" == EdgeType
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, IsMerge and 1 or 0)
  self.WidgetBP.HorizontalBox_Add:SetVisibility(IsMerge and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  local bShowHighlight = false
  if IsMerge then
    self.OriginGemController:SetGemData(GemChainEdgeViewData.SourceNodes[1], EdgeType)
    self.SecondGemController:SetGemData(GemChainEdgeViewData.SourceNodes[2], EdgeType)
    local SourceNode = GemChainEdgeViewData.SourceNodes[1]
    if SourceNode and SourceNode.bOwnershipStateAvailable and SourceNode.bOwnedForChainDisplay then
      bShowHighlight = true
    end
  else
    self.SecondGemController:SetGemData(GemChainEdgeViewData.SourceNodes[1], EdgeType)
  end
  self:SetWidgetLuaBindingValue("Img_Highlight_Visibility", bShowHighlight and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.FinalGemController:SetGemData(GemChainEdgeViewData.TargetNode, EdgeType)
end

function c_UMG_WP_GemHilbertActivatorCard_Slot:GetFirstGemSlotController()
  if self.GemChainEdgeViewData.EdgeType == "Merge" then
    return self.OriginGemController
  else
    return self.SecondGemController
  end
end

function c_UMG_WP_GemHilbertActivatorCard_Slot:SelectFirstGem()
  self:GetFirstGemSlotController():OnGemClick()
end

function c_UMG_WP_GemHilbertActivatorCard_Slot:OnFinalGemItemClick(GemItemObj)
  if self.CallBackHandles then
    for Obj, Callback in pairs(self.CallBackHandles) do
      Callback(Obj, GemItemObj)
    end
  end
end

function c_UMG_WP_GemHilbertActivatorCard_Slot:OnGemItemClick(GemItemObj)
  if self.CallBackHandles then
    for Obj, Callback in pairs(self.CallBackHandles) do
      Callback(Obj, GemItemObj)
    end
  end
end

function c_UMG_WP_GemHilbertActivatorCard_Slot:RegisterClickHandle(LuaObj, Callback)
  self.CallBackHandles[LuaObj] = Callback
end

function c_UMG_WP_GemHilbertActivatorCard_Slot:ClearClickHandle()
  self.CallBackHandles = {}
end

function c_UMG_WP_GemHilbertActivatorCard_Slot:OnUnInitialize()
  self:ClearClickHandle()
end

function c_UMG_WP_GemHilbertActivatorCard_Slot:OnShow()
end

function c_UMG_WP_GemHilbertActivatorCard_Slot:OnHidden()
end

return c_UMG_WP_GemHilbertActivatorCard_Slot
