local c_UMG_WP_GemCombination = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_WP_GemCombination:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.CallBackHandles = {}
  self.OriginGemController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.GemItem01)
  self.SecondGemController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.GemItem02)
  self.FinalGemController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.GemItem03)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.GemItem01, 0)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.GemItem02, 0)
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.GemItem03, 0)
  self.OriginGemController:RegistBtnClick(self, self.OnGemItemClick)
  self.SecondGemController:RegistBtnClick(self, self.OnGemItemClick)
  self.FinalGemController:RegistBtnClick(self, self.OnFinalGemItemClick)
end

function c_UMG_WP_GemCombination:SetGemByCombinationData(GemChainEdgeViewData)
  if not GemChainEdgeViewData then
    _SP.Logger.LogError("c_UMG_WP_GemCombination:SetGemByCombinationData GemChainEdgeViewData is nil pls check")
    return
  end
  self.GemChainEdgeViewData = GemChainEdgeViewData
  local EdgeType = GemChainEdgeViewData.EdgeType
  self.WidgetBP.HorizontalBox_Add:SetVisibility("Merge" == EdgeType and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  if "Merge" == EdgeType then
    self.OriginGemController:SetGemData(GemChainEdgeViewData.SourceNodes[1], EdgeType)
    self.SecondGemController:SetGemData(GemChainEdgeViewData.SourceNodes[2], EdgeType)
  else
    self.SecondGemController:SetGemData(GemChainEdgeViewData.SourceNodes[1], EdgeType)
  end
  self.FinalGemController:SetGemData(GemChainEdgeViewData.TargetNode, EdgeType)
end

function c_UMG_WP_GemCombination:GetFirstGemSlotController()
  if self.GemChainEdgeViewData.EdgeType == "Merge" then
    return self.OriginGemController
  else
    return self.SecondGemController
  end
end

function c_UMG_WP_GemCombination:SelectFirstGem()
  local FirstGemItem = self:GetFirstGemSlotController()
  if FirstGemItem then
    FirstGemItem:OnGemClick()
  end
  return FirstGemItem
end

function c_UMG_WP_GemCombination:OnFinalGemItemClick(GemItemObj)
  if self.CallBackHandles then
    for Obj, Callback in pairs(self.CallBackHandles) do
      Callback(Obj, GemItemObj)
    end
  end
end

function c_UMG_WP_GemCombination:OnGemItemClick(GemItemObj)
  if self.CallBackHandles then
    for Obj, Callback in pairs(self.CallBackHandles) do
      Callback(Obj, GemItemObj)
    end
  end
end

function c_UMG_WP_GemCombination:RegisterClickHandle(LuaObj, Callback)
  self.CallBackHandles[LuaObj] = Callback
end

function c_UMG_WP_GemCombination:ClearClickHandle()
  self.CallBackHandles = {}
end

function c_UMG_WP_GemCombination:OnUnInitialize()
  self:ClearClickHandle()
end

function c_UMG_WP_GemCombination:OnShow()
end

function c_UMG_WP_GemCombination:OnHidden()
end

return c_UMG_WP_GemCombination
