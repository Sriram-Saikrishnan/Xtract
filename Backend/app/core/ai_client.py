"""Provider switch: re-exports the extraction API from the claude or gemini
client according to settings.AI_PROVIDER (default: claude)."""
from app.config import settings

if settings.AI_PROVIDER.lower() == "gemini":
    from app.core.gemini_client import (  # noqa: F401
        build_extraction_model, build_extraction_prompt, extract_with_blueprint,
        generate_fields, get_mime_type, split_pdf_pages,
    )
else:
    from app.core.claude_client import (  # noqa: F401
        build_extraction_model, build_extraction_prompt, extract_with_blueprint,
        generate_fields, get_mime_type, split_pdf_pages,
    )
