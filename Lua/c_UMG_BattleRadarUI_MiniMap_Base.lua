local c_UMG_BattleRadarUI_MiniMap_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BattleRadarUI_MiniMap_Base:OnInitialize()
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
  _SP.Logger.LogWarn("c_UMG_BattleRadarUI_MiniMap_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BattleRadarUI_MiniMap_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BattleRadarUI_MiniMap_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BattleRadarUI_MiniMap_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BattleRadarUI_MiniMap_Base:OnShow Please override this function on Controller")
end

function c_UMG_BattleRadarUI_MiniMap_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BattleRadarUI_MiniMap_Base:OnHidden Please override this function on Controller")
end

return c_UMG_BattleRadarUI_MiniMap_Base
