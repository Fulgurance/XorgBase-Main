class Target < ISM::SemiVirtualSoftware

    def prepareInstallation
        super

        makeDirectory("#{builtSoftwareDirectoryPath}#{rootPath}/usr/share/fonts")

        makeLink(   target: "/usr/share/fonts/X11/OTF",
                    path:   "#{builtSoftwareDirectoryPath}#{rootPath}/usr/share/fonts/X11-OTF",
                    type:   :symbolicLinkByOverwrite)

        makeLink(   target: "/usr/share/fonts/X11/TTF",
                    path:   "#{builtSoftwareDirectoryPath}#{rootPath}/usr/share/fonts/X11-TTF",
                    type:   :symbolicLinkByOverwrite)
    end

end
