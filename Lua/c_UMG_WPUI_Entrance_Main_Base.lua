local c_UMG_WPUI_Entrance_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WPUI_Entrance_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CanvasPanel_Enter_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WPUI_Entrance_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WPUI_Entrance_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_WPUI_Entrance_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WPUI_Entrance_Main_Base:OnHidden Please override this function on Controller")
end

return c_UMG_WPUI_Entrance_Main_Base
