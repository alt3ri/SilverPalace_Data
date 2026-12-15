local c_UMG_RealtySystem_Legend = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_Legend:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_RealtySystem_Legend:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_RealtySystem_Legend:OnShow()
end

function c_UMG_RealtySystem_Legend:OnHidden()
end

function c_UMG_RealtySystem_Legend:SetVisibility(Visibility)
  self.WidgetBP:SetVisibility(Visibility)
end

function c_UMG_RealtySystem_Legend:SetClickEvent(ClickLuaFile, ClickCallback)
  self.ClickLuaFile = ClickLuaFile
  self.ClickCallback = ClickCallback
end

function c_UMG_RealtySystem_Legend:RefreshHouseInfo(HouseID, CurSurroundID, CurTrackID)
  local SelectVisibility = HouseID == CurSurroundID and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.WidgetBP.Focus:SetVisibility(SelectVisibility)
  local TrackVisibility = HouseID == CurTrackID and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.WidgetBP.UMG_RealtySystem_BeingTracked:SetVisibility(TrackVisibility)
  if TrackVisibility == UE.ESlateVisibility.SelfHitTestInvisible and not self.AlreadyShow then
    local args = {
      WidgetBP = self.WidgetBP.UMG_RealtySystem_BeingTracked,
      AnimationName = "Loop_BeingTracked",
      AnimationParams = {NumLoopsToPlay = 0}
    }
    self:PlayUserWidgetAnimation(args)
  end
  self.HouseID = HouseID
  local HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseTable, HouseID)
  local Pos = HouseData.Surround2DPos
  local tipsSlot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP)
  if tipsSlot then
    tipsSlot:SetPosition(UE.FVector2D(Pos.x, Pos.y))
  end
  local HouseModule = self:GetOtherSubModule("House")
  local IconPath = HouseModule:GetHouseIconPath(HouseID)
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon)
end

function c_UMG_RealtySystem_Legend:OnLoadIcon(IconTexture)
  if not IconTexture then
    return
  end
  self.WidgetBP.Icon_Realty:SetBrushFromTexture(IconTexture)
end

function c_UMG_RealtySystem_Legend:BindEvent_Btn_Click_OnClicked()
  if self.ClickCallback then
    self.ClickCallback(self.ClickLuaFile, self.HouseID)
  end
end

return c_UMG_RealtySystem_Legend
