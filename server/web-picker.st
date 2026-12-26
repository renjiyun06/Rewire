"Refresh the chat page and its PWA resources. The installation folder contains the generated CSS and wordmark."
[:folder |
    (Smalltalk compiler evaluate: (folder / 'web-design.st') contents)
        value: folder value: true ]