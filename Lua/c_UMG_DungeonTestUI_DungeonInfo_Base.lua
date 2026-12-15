local c_UMG_DungeonTestUI_DungeonInfo_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DungeonTestUI_DungeonInfo_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_ID_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Focus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_DungeonInfo_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_DungeonTestUI_DungeonInfo_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_DungeonInfo_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_DungeonTestUI_DungeonInfo_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_DungeonInfo_Base:OnShow Please override this function on Controller")
end

function c_UMG_DungeonTestUI_DungeonInfo_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_DungeonInfo_Base:OnHidden Please override this function on Controller")
end

function c_UMG_DungeonTestUI_DungeonInfo_Base:BindEvent_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_DungeonTestUI_DungeonInfo_Base:BindEvent_Btn_ClickArea_OnClicked Please override this function on Controller")
end

return c_UMG_DungeonTestUI_DungeonInfo_Base
