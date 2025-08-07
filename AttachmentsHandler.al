tableextension 50121 GeneralLedgerSetupExt extends "General Ledger Setup"
{
    fields
    {
        field(50100; "Allow Duplicate FileName"; Boolean)
        {
            Caption = 'Allow Duplicate FileName';
            DataClassification = CustomerContent;
        }
    }
}

pageextension 50121 GeneralLedgerSetupExt extends "General Ledger Setup"
{
    layout
    {
        addafter("Allow Posting To")
        {
            field("Allow Duplicate FileName"; Rec."Allow Duplicate FileName")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies whether duplicate file names are allowed for document attachments.';
            }
        }
    }
}

codeunit 50121 AttachmentsHandler
{
    [EventSubscriber(ObjectType::Table, Database::"Document Attachment", OnInsertAttachmentOnBeforeImportStream, '', false, false)]
    local procedure "Document Attachment_OnInsertAttachmentOnBeforeImportStream"(var DocumentAttachment: Record "Document Attachment"; FileName: Text)
    var
        DocumentAttachmentMgmt: Codeunit "Document Attachment Mgmt";
        FileManagement: Codeunit "File Management";
        GeneralLedgerSetup: Record "General Ledger Setup";
    begin
        if GeneralLedgerSetup.Get() then
            if not GeneralLedgerSetup."Allow Duplicate FileName" then
                if DocumentAttachmentMgmt.IsDuplicateFile(DocumentAttachment."Table ID", DocumentAttachment."No.", DocumentAttachment."Document Type", DocumentAttachment."Line No.", FileManagement.GetFileNameWithoutExtension(FileName), FileManagement.GetExtension(FileName)) then
                    Error('A document with the same name already exists.');
    end;
}
