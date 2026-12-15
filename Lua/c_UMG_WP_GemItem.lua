local c_UMG_WP_GemItem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_WP_GemItem:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_TabBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_ItemBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Focus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.ClickCallbacks = {}
  self.BtnClickHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_ClickArea.OnClicked, self, self.OnGemClick)
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_WP_GemItem:OnUnInitialize()
  if self.BtnClickHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BtnClickHandle)
    self.BtnClickHandle = nil
  end
  self:UnRegistAllBtnClick()
end

function c_UMG_WP_GemItem:OnShow()
end

function c_UMG_WP_GemItem:OnHidden()
end

function c_UMG_WP_GemItem:RegistBtnClick(Obj, Callback)
  self.ClickCallbacks[Obj] = Callback
end

function c_UMG_WP_GemItem:UnRegistBtnClick(Obj)
  if self.ClickCallbacks[Obj] then
    self.ClickCallbacks[Obj] = nil
  end
end

function c_UMG_WP_GemItem:UnRegistAllBtnClick()
  self.ClickCallbacks = nil
end

function c_UMG_WP_GemItem:OnGemClick()
  if self.ClickCallbacks then
    for Obj, Callback in pairs(self.ClickCallbacks) do
      Callback(Obj, self)
    end
  end
end

function c_UMG_WP_GemItem:SetGemData(GemData, GemType)
  if not GemData then
    _SP.Logger.LogError("c_UMG_WP_GemItem:SetGemData GemData is nil pls check")
    return
  end
  self:_SetGemType(GemType)
  self:InitGemVisi()
  self.GemData = GemData
  self:SetGemIcon(GemData.GemID)
  if self:IsMergeNode() then
    self:SetCurrent(GemData.NodeRole == "Current")
    if GemData.NodeRole == "Source" and GemData.bOwnershipStateAvailable then
      self:SetOwned(GemData.bOwnedForChainDisplay)
    end
  else
    self:SetCurrent(GemData.NodeRole == "Source")
  end
  self:ControlGemBtnVisible(true)
end

function c_UMG_WP_GemItem:_SetGemType(GemType)
  self.GemType = GemType
end

function c_UMG_WP_GemItem:IsMergeNode()
  return self.GemType == "Merge"
end

function c_UMG_WP_GemItem:GetGemData()
  return self.GemData
end

function c_UMG_WP_GemItem:SetCurrent(bCurrent)
  self.WidgetBP.Img_Current:SetVisibility(bCurrent and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Img_CurrentArrow:SetVisibility(bCurrent and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_WP_GemItem:SetOwned(bOwned)
  self.WidgetBP.Img_Check:SetVisibility(bOwned and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_WP_GemItem:SetSelected(bSelected)
  self.WidgetBP.Select:SetVisibility(bSelected and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_WP_GemItem:SetCycleShow(bShowCycle)
  self.WidgetBP.Img_Cycle:SetVisibility(bShowCycle and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_WP_GemItem:SetTabBGVisi(bVisi)
  self:SetWidgetLuaBindingValue("Img_TabBg_Visibility", bVisi and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_WP_GemItem:SetItemBGVisi(bVisi)
  self:SetWidgetLuaBindingValue("Img_ItemBg_Visibility", bVisi and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_WP_GemItem:SetFocusVisi(bVisi)
  self:SetWidgetLuaBindingValue("Focus_Visibility", bVisi and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_WP_GemItem:OnLoadedIcon(Texture, UImage)
  if not Texture or not UImage then
    return
  end
  UImage:SetBrushFromTexture(Texture)
end

function c_UMG_WP_GemItem:InitGemVisi()
  self:SetCurrent(false)
  self:SetItemBGVisi(false)
  self:SetOwned(false)
  self:SetSelected(false)
  self:SetCycleShow(false)
  self:SetTabBGVisi(false)
end

function c_UMG_WP_GemItem:SetTitleShowGemData(GemData, bShowTitleGemBG)
  self:InitGemVisi()
  self:SetGemIcon(GemData.GemID)
  self:SetTabBGVisi(bShowTitleGemBG)
  self:SetFocusVisi(bShowTitleGemBG)
  self:ControlGemBtnVisible()
end

function c_UMG_WP_GemItem:ControlGemBtnVisible(bBtnVisible)
  self.WidgetBP:SetVisibility(bBtnVisible and UE.ESlateVisibility.Visible or UE.ESlateVisibility.HitTestInvisible)
end

function c_UMG_WP_GemItem:SetGemIcon(GemID)
  self.GemID = GemID
  self.MaxGemLevel = nil
  local GemDataConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPGem, GemID)
  if GemDataConfig and GemDataConfig.GemIcon then
    self:LoadIcon(GemDataConfig.GemIcon, self, self.OnLoadedIcon, self.WidgetBP.Img_Activator)
  end
end

function c_UMG_WP_GemItem:GetMaxGemLevel()
  if not self.GemID then
    _SP.Logger.LogError("c_UMG_WP_GemItem:GetMaxLevel self.GemID is nil pls check")
    return
  end
  if not self.MaxGemLevel then
    local GemDataConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPGem, self.GemID)
    if not GemDataConfig then
      _SP.Logger.LogError("c_UMG_WP_GemItem:GetMaxGemLevel GemDataConfig is nil pls check")
      return 1
    end
    self.MaxGemLevel = GemDataConfig.GemLevelMax
  end
  return self.MaxGemLevel
end

function c_UMG_WP_GemItem:GetGemLevel()
  local GemLevel = 1
  if self.GemData then
    GemLevel = self.GemData.GemLevel or 1
  end
  return GemLevel
end

return c_UMG_WP_GemItem
