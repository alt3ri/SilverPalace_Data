local c_UMG_Chat_Expression_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Chat_Expression_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Key_Left_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Right_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Chat_Expression_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Chat_Expression_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Chat_Expression_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Chat_Expression_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Chat_Expression_Base:OnShow Please override this function on Controller")
end

function c_UMG_Chat_Expression_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Chat_Expression_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Chat_Expression_Base:BindEvent_UniFallView_Item_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_Chat_Expression_Base:BindEvent_UniFallView_Item_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_Chat_Expression_Base:BindEvent_UniFallView_Item_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_Chat_Expression_Base:BindEvent_UniFallView_Item_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_Chat_Expression_Base:BindEvent_UniFallView_Tab_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_Chat_Expression_Base:BindEvent_UniFallView_Tab_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_Chat_Expression_Base:BindEvent_UniFallView_Tab_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_Chat_Expression_Base:BindEvent_UniFallView_Tab_BP_OnEntryReleased Please override this function on Controller")
end

return c_UMG_Chat_Expression_Base
