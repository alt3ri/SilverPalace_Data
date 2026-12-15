local c_UMG_BattleRadarUI_MiniMap = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local SPUILib = UE.USPUIFunctionLibrary

function c_UMG_BattleRadarUI_MiniMap:OnInitialize(WaitingList)
  self.GeneratedVMBindInfo_ReadOnly = {
    Hero_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Hero_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Hero_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Hero_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Hero_Img_Pointer_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Hero_Img_Pointer_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_MapView_Bg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Hero_Img_Pointer_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Hero_Img_Pointer_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Hero_Img_Pointer_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Hero_Img_Pointer_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Hero_Img_Radius_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Hero_Img_Radius_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Hero_Img_Radius_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Hero_Img_Radius_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Hero_Img_Radius_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Hero_Img_Radius_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Hero_View_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Hero_View_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Hero_View_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Hero_View_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pointer_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Pointer_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Pointer_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pointer_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_EnemyPool_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CanvasPanel_EnemyPool_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_EnemyPool_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_EnemyPool_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_TagPool_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CanvasPanel_TagPool_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_TagPool_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_TagPool_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_MapView_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_MapView_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_MapView_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_MapView_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_MapView_MapFrame_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_MapView_MapFrame_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_MapView_MapFrame_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_MapView_MapFrame_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_MapView_Bg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_MapView_Bg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_MapView_Bg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_MapView_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_MapView_Bg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_MapView_Frame_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_MapView_Frame_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_MapView_Frame_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_MapView_Frame_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RetainerBox_Map_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RetainerBox_Map_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RetainerBox_Map_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RetainerBox_Map_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_View_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CanvasPanel_View_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_View_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_View_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self:SetWidgetLuaBindingValue("UMG_MapView_Bg_RenderOpacity", 0)
  self.BattleRadarUIModule = self:GetOtherSubModule("BattleRadarUI")
  self.BattleRadarUIModule:SetBigMonsterIconScale(self.WidgetBP.BigMonsterIconScale)
  self.MiniMapSys = self:GetSubModuleSystem("BattleRadarUI")
  self.MapView = self.WidgetBP.UMG_MapView
  self.ViewSize = self.WidgetBP.RetainerBox_Map.Slot:GetSize()
  self.ViewPos = UE.FVector2D(self.ViewSize.X * 0.5, self.ViewSize.Y * 0.5)
  local WorldRegion = self:GetOtherSubModule("WorldRegionModule")
  if WorldRegion then
    self.WorldID = WorldRegion:GetCurrentWorldID()
  else
    self.WorldID = 1
  end
  self:InitMapViewMgr()
  self.MapMode = self.ParentSubModule.MapMode
end

function c_UMG_BattleRadarUI_MiniMap:InitMapViewMgr()
  self.MapUISubModule = self:GetOtherSubModule("MapUISubModule")
  if not self.MapUISubModule then
    _SP.Logger.LogError("c_UMG_BattleRadarUI_MiniMap:InitMapViewMgr MapUISubModule is nil")
    return
  end
  self.MapSubModule = self:GetOtherSubModule("MapSubModule")
  if not self.MapSubModule then
    _SP.Logger.LogError("c_UMG_BattleRadarUI_MiniMap:InitMapViewMgr MapSubModule is nil")
    return
  end
  self.MapUISys = self.MapUISubModule:GetSubModuleSystem("MapUI")
  self.MapSys = self.MapSubModule:GetSubModuleSystem("Map")
  self.MapConfig = self.MapSys:GetMapConfig(3)
  if self.MapConfig and self.MapUISys and self.MapView then
    self.MapViewMgr = self.MapUISys:CreateMapViewMgr(self.WorldID, _SP.DataManager.DataEnumTypeConfig.MapType.BattleRadar, self.MapView, self.MapConfig)
    self.MapViewMgr:SetTagParent(self.WidgetBP.CanvasPanel_EnemyPool, 20)
    self.MapViewMgr:SetTrackTagParent(self.WidgetBP.CanvasPanel_TagPool)
    self.MapView:SetSpecifyMapWidgetSize(self.ViewSize)
    self.MiniMapMgr = self.MapUISys:CreateMiniMapMgr()
    self.MapView.LongAxisRatio, self.MapView.MinorAxisRatio = 1, 1
  end
  self.BindID_MapViewUpdate = self.MapUISys:RegisterNotifyUpdateMapView(self, self.OnNeedUpdateMapView)
end

function c_UMG_BattleRadarUI_MiniMap:InitAndLoadMapData(WaitingList)
  if self.MiniMapMgr and self.MapViewMgr then
    self.MiniMapMgr:InitBattleRadarMiniMap(self.MapViewMgr, self.ViewSize, self.ViewPos, WaitingList)
  end
end

function c_UMG_BattleRadarUI_MiniMap:CreateMapViewMgr()
end

function c_UMG_BattleRadarUI_MiniMap:OnUnInitialize()
  if self.BindID_MapViewUpdate and self.MapUISys then
    self.MapUISys:UnRegisterNotifyUpdateMapView(self.BindID_MapViewUpdate)
  end
  self.BindID_MapViewUpdate = nil
  if self.MiniMapMgr and self.MiniMapMgr.UnInitialize then
    self.MiniMapMgr:UnInitialize()
  end
  self.MiniMapMgr = nil
  if self.MapViewMgr and self.MapViewMgr.OnDestroy then
    self.MapViewMgr:OnDestroy()
  end
  self.MapViewMgr = nil
  self.MapView = nil
  self.ViewSize = nil
  self.ViewPos = nil
  self.MapConfig = nil
  self.MapUISys = nil
  self.MapSys = nil
  self.MapUISubModule = nil
  self.MapSubModule = nil
  self.MiniMapSys = nil
end

function c_UMG_BattleRadarUI_MiniMap:OnShow()
  if self.MapUISys then
    self.MapUISys:SwitchToMiniMapDataMode(self.MapUISys.SubModuleConfig.MiniMapDataMode.BattleRadar)
  end
  self.WidgetBP.Hero.View:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:ChangeMapMode(self.MapMode)
end

function c_UMG_BattleRadarUI_MiniMap:UpdateMap(DeltaTime)
  if self.MiniMapMgr and self.MiniMapMgr.WaitInitHandle then
    self.MiniMapMgr:TickInit(DeltaTime)
  end
  if not self.bIsShow then
    return
  end
  if self.MiniMapMgr then
    self.MiniMapMgr:UpdateBattleRadarIconRotate(self.WidgetBP)
    self.MiniMapMgr:UpdateMapTags(DeltaTime)
  end
end

function c_UMG_BattleRadarUI_MiniMap:OnNeedUpdateMapView(DeltaTime)
  if not self.bIsShow then
    return
  end
  if self.MiniMapMgr then
    self.MiniMapMgr:UpdateMapView(DeltaTime)
  end
end

function c_UMG_BattleRadarUI_MiniMap:ChangeMapMode(MapMode)
  if not MapMode then
    return
  end
  if self.MiniMapMgr then
    self.MiniMapMgr:UpdateMapRotateMode(self.WidgetBP, MapMode)
  end
end

function c_UMG_BattleRadarUI_MiniMap:OnHidden()
end

return c_UMG_BattleRadarUI_MiniMap
