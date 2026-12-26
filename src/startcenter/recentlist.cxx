// SPDX-License-Identifier: MPL-2.0
// L.O.- Nero: single-column rendering for the LibreOffice 26.8.0.3 Start Center.
#include <sal/config.h>
#include <rtl/bootstrap.hxx>
#include <com/sun/star/awt/XWindow.hpp>
#include <com/sun/star/uno/XComponentContext.hpp>
#include <com/sun/star/uno/Reference.hxx>
#include <sfx2/thumbnailview.hxx>
#include <sfx2/thumbnailviewitem.hxx>
#include <toolkit/helper/vclunohelper.hxx>
#include <vcl/layout.hxx>
#include <vcl/outdev.hxx>
#include <vcl/rendercontext/DrawTextFlags.hxx>
#include <vcl/settings.hxx>
#include <vcl/svapp.hxx>
#include "recentdocsviewitem.hxx"
#include <algorithm>
#include <memory>

using namespace css;
using WindowRef = uno::Reference<awt::XWindow>;
using ComponentRef = uno::Reference<uno::XInterface>;

extern "C" uno::XInterface* com_sun_star_comp_sfx2_BackingComp_get_implementation(
    uno::XComponentContext*, uno::Sequence<uno::Any> const&);

namespace
{
// Work on the actual view. Pointers to the protected base members avoid cloning the model
// or casting it to an unrelated derived instance. No controller or document is retained.
struct Rows : ThumbnailView
{
    static auto& items(ThumbnailView& view) { return view.*(&Rows::mFilteredItemList); }
    static void layout(void* data, const Size& size)
    {
        auto& view = *static_cast<ThumbnailView*>(data);
        view.SetOutputSizePixel(size);
        if (size.Width() <= 0 || size.Height() <= 0)
            return;
        constexpr tools::Long padding = THUMBNAILVIEW_ITEM_CORNER;
        auto scroll = (view.*(&Rows::mxScrolledWindow))->get_scroll_thickness();
        auto width = std::max<tools::Long>(1, size.Width() - scroll - 2*padding - 18);
        auto height = std::max<tools::Long>(32, view.GetTextHeight() + 13);
        view.*(&Rows::mnVItemSpace) = 0;
        view.setItemDimensions(width, 0, height - 2*padding, padding);
        view.Resize();
    }
};

Color blend(Color bg, Color fg, sal_uInt8 transparency)
{
    bg.Merge(fg, transparency);
    return bg;
}

void paint(void* data, weld::DrawingArea::draw_args args)
{
    auto& view = *static_cast<ThumbnailView*>(data);
    auto& items = Rows::items(view);
    auto& out = args.first;
    auto restore = out.ScopedPush(vcl::PushFlags::ALL);
    auto const& style = out.GetSettings().GetStyleSettings();
    const Color bg = style.GetWindowColor(), text = style.GetWindowTextColor();
    const bool contrast = style.GetHighContrastMode();
    const Color secondary = contrast ? text : blend(bg, text, 103);
    out.SetLineColor();
    out.SetTextFillColor();
    out.SetFillColor(bg);
    out.DrawRect(args.second);
    vcl::Font body(out.GetFont());
    if (!contrast)
        body.SetFontHeight(std::max<tools::Long>(12, body.GetFontHeight() - 2));
    vcl::Font detail(body);
    if (!contrast)
        detail.SetFontHeight(std::max<tools::Long>(11, body.GetFontHeight() - 1));
    if (items.empty())
    {
        out.SetFont(body);
        out.SetTextColor(secondary);
        out.DrawText(tools::Rectangle(Point(), view.GetOutputSizePixel()),
                     u"暂无可显示的最近文档"_ustr, DrawTextFlags::Center | DrawTextFlags::VCenter);
    }
    for (auto item : items)
    {
        // RecentDocsView::insertItem always adds RecentDocsViewItem objects.
        auto& row = *item;
        if (!row.maPreview.IsEmpty())
            row.maPreview.SetEmpty();
        const auto& r = row.getDrawArea();
        if (!row.isVisible() || !r.Overlaps(args.second))
            continue;
        const bool hover = row.isHighlighted();
        const bool selected = row.isSelected() && view.HasFocus();
        if (selected || hover)
        {
            Color accent = style.GetHighlightColor();
            out.SetFillColor(contrast ? accent : blend(bg, accent, selected ? 212 : 231));
            out.DrawRect(r, 5, 5);
        }
        else
        {
            out.SetFillColor(blend(bg, text, 241));
            out.DrawRect(tools::Rectangle(Point(r.Left()+34, r.Bottom()), Size(std::max<tools::Long>(1,r.GetWidth()-68),1)));
        }
        Color primary = (selected || hover) && contrast ? style.GetHighlightTextColor() : text;
        auto draw = [&](tools::Long x1, tools::Long x2, const OUString& label, Color color, DrawTextFlags flags) {
            if (x2 <= x1 || label.isEmpty())
                return;
            out.SetTextColor(color);
            out.DrawText(tools::Rectangle(x1, r.Top(), x2, r.Bottom()), label,
                DrawTextFlags::VCenter | DrawTextFlags::Clip | flags);
        };

        OUString path = row.getHelpText();
        sal_Int32 slash = path.lastIndexOf('/');
        OUString name = path.startsWith("/") ? path.copy(slash + 1) : row.maTitle;
        if (name.isEmpty())
            name = row.maTitle;
        OUString folder;
        if (slash > 0 && path.startsWith("/"))
        {
            OUString parent = path.copy(0, slash);
            folder = parent.copy(parent.lastIndexOf('/') + 1);
        }
        sal_Int32 dot = name.lastIndexOf('.');
        OUString extension;
        if (path.startsWith("/") && dot > 0 && dot+1 < name.getLength() && name.getLength()-dot <= 9 && r.GetWidth() >= 385)
        {
            extension = name.copy(dot+1).toAsciiUpperCase();
            name = name.copy(0,dot);
        }
        const tools::Long left = r.Left()+35, right = r.Right()-35;
        const tools::Long metadata = right - (extension.isEmpty() ? 0 : 80);
        const bool wide = r.GetWidth() >= 585;
        const auto divider = wide ? r.Left() + r.GetWidth()*62/100 : metadata;
        out.SetFont(body);
        draw(left, divider-7, name, primary, DrawTextFlags::Left | DrawTextFlags::CenterEllipsis);
        out.SetFont(detail);
        const auto muted = contrast ? primary : secondary;
        if (wide)
            draw(divider+12, metadata-6, folder, muted, DrawTextFlags::Left | DrawTextFlags::EndEllipsis);
        draw(metadata, right, extension, muted, DrawTextFlags::Right | DrawTextFlags::EndEllipsis);

        // Keep the original pin/remove hit targets and all original mouse and keyboard handlers.
        const bool pinned = static_cast<const RecentDocsViewItem*>(item)->isPinned();
        if (hover || pinned)
        {
            Bitmap pin(pinned ? u"res/recentdoc_pin_highlighted.png"_ustr : u"res/recentdoc_pin.png"_ustr);
            out.DrawBitmap(r.TopLeft() + Point(5,5), pin);
        }
        if (hover)
        {
            Bitmap close(u"res/recentdoc_remove.png"_ustr);
            out.DrawBitmap(Point(r.Right()-close.GetSizePixel().Width()-5, r.Top()+5), close);
        }
    }
    view.ClearInvalidateFlags();
}

OUString tooltip(void* data, tools::Rectangle& rect)
{
    auto& view = *static_cast<ThumbnailView*>(data);
    const Point p = rect.TopLeft();
    for (auto item : Rows::items(view))
    {
        const auto& r = item->getDrawArea();
        if (!item->isVisible() || !r.Contains(p))
            continue;
        const tools::Rectangle pin(r.TopLeft() + Point(5,5), Size(24,24));
        const tools::Rectangle remove(Point(r.Right()-29, r.Top()+5), Size(24,24));
        if (pin.Contains(p))
        {
            rect = pin;
            return static_cast<RecentDocsViewItem*>(item)->isPinned() ? u"取消置顶"_ustr : u"置顶"_ustr;
        }
        if (remove.Contains(p))
        {
            rect = remove;
            return u"从最近记录中移除，保留文件"_ustr;
        }
        rect = r;
        return item->getHelpText();
    }
    return {};
}

VclDrawingArea* recentArea(vcl::Window& w)
{
    if (w.get_id() == u"all_recent")
        return dynamic_cast<VclDrawingArea*>(&w);
    for (sal_uInt16 i=0; i<w.GetChildCount(); ++i)
        if (auto child = w.GetChild(i))
            if (auto found = recentArea(*child))
                return found;
    return nullptr;
}

void ready(void*, void* arg)
{
    std::unique_ptr<ComponentRef> component(static_cast<ComponentRef*>(arg));
    try
    {
        WindowRef window(*component, uno::UNO_QUERY);
        if (!window.is())
            return;
        auto root = VCLUnoHelper::GetWindow(window);
        if (!root || root->isDisposed())
            return;
        auto area = recentArea(*root);
        if (!area)
            return;
        auto controller = static_cast<weld::CustomWidgetController*>(area->GetUserData());
        auto view = dynamic_cast<ThumbnailView*>(controller);
        if (!view || !view->GetDrawingArea())
            return;
        auto drawing = view->GetDrawingArea();
        drawing->connect_size_allocate({});
        drawing->connect_size_allocate(LINK_NONMEMBER(view, Rows::layout));
        drawing->connect_draw(LINK_NONMEMBER(view, paint));
        drawing->connect_query_tooltip(LINK_NONMEMBER(view, tooltip));
        Rows::layout(view, area->GetOutputSizePixel());
    }
    catch (uno::Exception const&)
    {
        // The start center may have been closed before the posted event.
    }
}
}

// Delegate to the bundled StartModule service. Only the recent-file drawing area is customized.
extern "C" SAL_DLLPUBLIC_EXPORT uno::XInterface* lo_nero_StartCenter_get_implementation(
    uno::XComponentContext* context, uno::Sequence<uno::Any> const& args)
{
    auto controller = com_sun_star_comp_sfx2_BackingComp_get_implementation(context, args);
    OUString buildId = u"${$LO_LIB_DIR/../Resources/versionrc:buildid}"_ustr;
    rtl::Bootstrap::expandMacros(buildId);
    if (controller && buildId == u"bce0998afefdbc355585ca324285661a2170ba77")
    {
        auto ref = std::make_unique<ComponentRef>(controller);
        if (Application::PostUserEvent(LINK_NONMEMBER(nullptr, ready), ref.get()))
            ref.release();
    }
    return controller;
}
