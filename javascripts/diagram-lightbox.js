(() => {
    const showDiagramLightbox = () => {
        const dialog = document.createElement("dialog");
        dialog.className = "mermaid-lightbox";
        dialog.setAttribute("aria-label", "Enlarged Mermaid diagram");

        const closeButton = document.createElement("button");
        closeButton.className = "mermaid-lightbox-close";
        closeButton.type = "button";
        closeButton.textContent = "Close";

        const image = document.createElement("img");
        image.alt = "Enlarged Mermaid diagram";

        dialog.append(closeButton, image);
        document.body.append(dialog);

        let imageUrl;
        const clearImage = () => {
            image.removeAttribute("src");
            if (imageUrl) {
                URL.revokeObjectURL(imageUrl);
                imageUrl = undefined;
            }
        };

        closeButton.addEventListener("click", () => dialog.close());
        dialog.addEventListener("click", (event) => {
            if (event.target === dialog) {
                dialog.close();
            }
        });
        dialog.addEventListener("close", clearImage);

        document.addEventListener("click", (event) => {
            if (!(event.target instanceof Element)) {
                return;
            }

            const svg = event.target.closest(".mermaid svg");
            if (!svg || dialog.open) {
                return;
            }

            clearImage();
            const svgMarkup = new XMLSerializer().serializeToString(svg);
            imageUrl = URL.createObjectURL(new Blob([svgMarkup], {
                type: "image/svg+xml"
            }));
            image.src = imageUrl;
            dialog.showModal();
        });
    };

    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", showDiagramLightbox, { once: true });
    } else {
        showDiagramLightbox();
    }
})();
