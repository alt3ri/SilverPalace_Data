local c_UMG_DetectiveGuideUI_DungeonPanel_New_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DetectiveGuideUI_DungeonPanel_New_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Switcher_Content_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Txt_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Time_Material_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Time_Material_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Time_Monster_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_DetectiveGuideUI_DungeonPanel_New_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_DetectiveGuideUI_DungeonPanel_New_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_DetectiveGuideUI_DungeonPanel_New_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_DetectiveGuideUI_DungeonPanel_New_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_DetectiveGuideUI_DungeonPanel_New_Base:OnShow Please override this function on Controller")
end

function c_UMG_DetectiveGuideUI_DungeonPanel_New_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_DetectiveGuideUI_DungeonPanel_New_Base:OnHidden Please override this function on Controller")
end

return c_UMG_DetectiveGuideUI_DungeonPanel_New_Base
