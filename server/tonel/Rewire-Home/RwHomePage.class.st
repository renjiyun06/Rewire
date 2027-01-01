Class {
	#name : 'RwHomePage',
	#superclass : 'Object',
	#category : 'Rewire-Home',
	#package : 'Rewire-Home'
}

{ #category : 'rendering' }
RwHomePage class >> baseUrl [
    ^ 'http://', RwMcpServer authority
]

{ #category : 'node sessions' }
RwHomePage class >> chatLayout [
    ^ '<svg width="0" height="0" aria-hidden="true" style="position:absolute;visibility:hidden">
  <symbol id="rw-add" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M4 12H20M12 4V20"/></symbol>
  <symbol id="rw-archive" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M4 7h16v14H4zM3 3h18v4H3zM10 11h4"/></symbol>
  <symbol id="rw-arrow-left" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M9 5L2 12L9 19M2 12H21"/></symbol>
  <symbol id="rw-arrow-right" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 12H21M13 4L21 12L13 20"/></symbol>
  <symbol id="rw-brain" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M12 6a3.5 3.5 0 0 0-7 0v1a4 4 0 0 0-1.5 6.8A4 4 0 0 0 5 19a3.7 3.7 0 0 0 7-1.5V6a3.5 3.5 0 0 1 7 0v1a4 4 0 0 1 1.5 6.8A4 4 0 0 1 19 19a3.7 3.7 0 0 1-7-1.5M5 7Q5 9 7 9M19 7Q19 9 17 9M8 14Q12 14 12 10Q12 14 16 14"/></symbol>
  <symbol id="rw-chat" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M6 4H18Q21 4 21 7V14Q21 17 18 17H10L4 21V17Q3 16 3 14V7Q3 4 6 4ZM8 9H16M8 12.5H13"/></symbol>
  <symbol id="rw-check" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M5 12L10 17L19 7"/></symbol>
  <symbol id="rw-chevron-down" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M6 9L12 15L18 9"/></symbol>
  <symbol id="rw-chevron-left" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M15 5L8 12L15 19"/></symbol>
  <symbol id="rw-chevron-right" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M9 5L16 12L9 19"/></symbol>
  <symbol id="rw-chevron-up" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M6 15L12 9L18 15"/></symbol>
  <symbol id="rw-close" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M6 6L18 18M18 6L6 18"/></symbol>
  <symbol id="rw-code" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M8 7l-6 5 6 5M16 7l6 5-6 5M14 4l-4 16"/></symbol>
  <symbol id="rw-collapse-sidebar" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M6 4H18Q22 4 22 8V16Q22 20 18 20H6Q2 20 2 16V8Q2 4 6 4ZM9 4V20"/></symbol>
  <symbol id="rw-context" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M4 5h16M4 9h11M3 14h3m4 0h4m4 0h3M4 19h9"/></symbol>
  <symbol id="rw-download" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M12 3V15M7 10L12 15L17 10M4 14V19Q4 21 6 21H18Q20 21 20 19V14"/></symbol>
  <symbol id="rw-edit" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M4 20L5 15L16 4Q18 2 20 4T20 8L9 19ZM14 6L18 10"/></symbol>
  <symbol id="rw-effort" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M5 18V15M11 18V10M17 18V5"/></symbol>
  <symbol id="rw-executor" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M5 4H19Q22 4 22 7V17Q22 20 19 20H5Q2 20 2 17V7Q2 4 5 4ZM6.5 9L9.5 12L6.5 15M12.5 15H17.5"/></symbol>
  <symbol id="rw-expand-sidebar" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M6 4H18Q22 4 22 8V16Q22 20 18 20H6Q2 20 2 16V8Q2 4 6 4ZM7 4V20"/></symbol>
  <symbol id="rw-fast" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M13.5 2L4 14H11L10 22L20 9.8H13L13.5 2Z"/></symbol>
  <symbol id="rw-file" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M6 3H14L19 8V21H6ZM14 3V8H19M9 12H16M9 16H14"/></symbol>
  <symbol id="rw-hide-password" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M2 12Q6 4.5 12 4.5T22 12Q18 19.5 12 19.5T2 12ZM15 12A3 3 0 1 1 9 12A3 3 0 1 1 15 12ZM3.5 3.5L20.5 20.5"/></symbol>
  <symbol id="rw-image" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 4h18v16H3zM3 17l6-6 4 4 3-3 5 5M15 8h1"/></symbol>
  <symbol id="rw-info" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M21 12A9 9 0 1 1 3 12A9 9 0 1 1 21 12ZM12 11V16M12 7.8V8"/></symbol>
  <symbol id="rw-install" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M17 11V19Q17 21 15 21H6Q4 21 4 19V5Q4 3 6 3H12M9 17.5H12M18 2V8M15 5H21"/></symbol>
  <symbol id="rw-laptop" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M4 16V6Q4 4 6 4H18Q20 4 20 6V16ZM2 19H22"/></symbol>
  <symbol id="rw-last" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M12 3V16M7 11L12 16L17 11M5 21H19"/></symbol>
  <symbol id="rw-login-lock" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M5 10H19V21H5ZM8 10V7A4 4 0 0 1 16 7V10M12 14V17"/></symbol>
  <symbol id="rw-login-user" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M16 7A4 4 0 1 1 8 7A4 4 0 1 1 16 7ZM4 21V19Q4 14 12 14T20 19V21"/></symbol>
  <symbol id="rw-logout" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M10 3H4V21H10M9 12H21M16 7L21 12L16 17"/></symbol>
  <symbol id="rw-mic" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M8.5 6a3.5 3.5 0 0 1 7 0v5a3.5 3.5 0 0 1-7 0ZM5 10.5v.5a7 7 0 0 0 14 0v-.5M12 18v3.5"/></symbol>
  <symbol id="rw-model" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 7L12 2L21 7V17L12 22L3 17ZM3 7L12 12L21 7M12 12V22"/></symbol>
  <symbol id="rw-monitor" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M5 4.5H19Q21 4.5 21 6.5V15Q21 17 19 17H5Q3 17 3 15V6.5Q3 4.5 5 4.5ZM12 17V20.5M8 20.5H16"/></symbol>
  <symbol id="rw-movie" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 5h13v14H3zM16 10l5-3v10l-5-3z"/></symbol>
  <symbol id="rw-note" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M4 4H20V16H9L4 20ZM8 8H16M8 12H12"/></symbol>
  <symbol id="rw-pause" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M8 5v14M16 5v14"/></symbol>
  <symbol id="rw-pdf" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M5 2h10l4 4v16H5zM14 2v5h5M8 17q5-6 4-9t1 5q2 3 4 2t-5-1q-5 2-4 3"/></symbol>
  <symbol id="rw-plan" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 7L5 9L9 4M12 7H21M3 17L5 19L9 14M12 17H21"/></symbol>
  <symbol id="rw-play" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M6 4l14 8-14 8z"/></symbol>
  <symbol id="rw-pulse" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M2 12H7L10 4L14 20L17 12H22"/></symbol>
  <symbol id="rw-reset" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M4 10A8 8 0 1 1 5.4 17M4 4V10H10"/></symbol>
  <symbol id="rw-search" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M15 15L21 21M17 10A7 7 0 1 1 3 10A7 7 0 1 1 17 10Z"/></symbol>
  <symbol id="rw-send" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M12 19V5M5.5 11.5 12 5 18.5 11.5"/></symbol>
  <symbol id="rw-settings" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M10 4.5L10.6 1.6L13.4 1.6L14 4.5A7.76 7.76 0 0 1 15.89 5.28L18.36 3.66L20.34 5.64L18.72 8.11A7.76 7.76 0 0 1 19.5 10L22.4 10.6L22.4 13.4L19.5 14A7.76 7.76 0 0 1 18.72 15.89L20.34 18.36L18.36 20.34L15.89 18.72A7.76 7.76 0 0 1 14 19.5L13.4 22.4L10.6 22.4L10 19.5A7.76 7.76 0 0 1 8.11 18.72L5.64 20.34L3.66 18.36L5.28 15.89A7.76 7.76 0 0 1 4.5 14L1.6 13.4L1.6 10.6L4.5 10A7.76 7.76 0 0 1 5.28 8.11L3.66 5.64L5.64 3.66L8.11 5.28A7.76 7.76 0 0 1 10 4.5ZM15.5 12A3.5 3.5 0 1 1 8.5 12A3.5 3.5 0 1 1 15.5 12Z"/></symbol>
  <symbol id="rw-sheet" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 4h18v16H3zM3 9h18M3 14h18M9 9v11"/></symbol>
  <symbol id="rw-shell" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M4 6L10 12L4 18M12 18H20"/></symbol>
  <symbol id="rw-show-password" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M2 12Q6 4.5 12 4.5T22 12Q18 19.5 12 19.5T2 12ZM15 12A3 3 0 1 1 9 12A3 3 0 1 1 15 12Z"/></symbol>
  <symbol id="rw-slides" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 4h18v13H3zM12 17v4M8 21h8M7 9h10M7 12h5"/></symbol>
  <symbol id="rw-sound" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M9 17V6l11-2v12M9 17a3 3 0 1 1-3-3h3M20 16a3 3 0 1 1-3-3h3"/></symbol>
  <symbol id="rw-spinner" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M12 3A9 9 0 0 1 18.364 18.364M12 21A9 9 0 0 1 5.636 5.636"/></symbol>
  <symbol id="rw-stop" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M5 5h14v14H5z"/></symbol>
  <symbol id="rw-tool" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M21 7A6.5 6.5 0 0 1 13 15L7 21A2.83 2.83 0 0 1 3 17L9 11A6.5 6.5 0 0 1 17 3L13 7L14 10L17 11Z"/></symbol>
  <symbol id="rw-upload" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M12 16V3M7 8L12 3L17 8M4 14V19Q4 21 6 21H18Q20 21 20 19V14"/></symbol>
  <symbol id="rw-warn" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M12 8V13M12 16V16.2M21 12A9 9 0 1 1 3 12A9 9 0 1 1 21 12Z"/></symbol>
  <symbol id="rw-window-maximize" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M5 5H19V19H5Z"/></symbol>
  <symbol id="rw-window-minimize" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M5 12H19"/></symbol>
  <symbol id="rw-window-restore" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M5 8H16V19H5ZM8 8V5H19V16H16"/></symbol>
  <symbol id="session-icon-chat" data-group="常用" data-icon="chat" data-title="对话" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M6 4H18Q21 4 21 7V14Q21 17 18 17H10L4 21V17Q3 16 3 14V7Q3 4 6 4ZM8 9H16M8 12.5H13"/></symbol>
  <symbol id="session-icon-folder" data-group="常用" data-icon="folder" data-title="文件夹" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 7Q3 5 5 5H10L12 8H19Q21 8 21 10V17Q21 20 18 20H6Q3 20 3 17ZM3 11H21"/></symbol>
  <symbol id="session-icon-book" data-group="常用" data-icon="book" data-title="阅读" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M12 6Q7 3 2 5V19Q7 17 12 20Q17 17 22 19V5Q17 3 12 6V20"/></symbol>
  <symbol id="session-icon-code" data-group="常用" data-icon="code" data-title="代码" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M7 7L2 12L7 17M17 7L22 12L17 17M14 4L10 20"/></symbol>
  <symbol id="session-icon-briefcase" data-group="常用" data-icon="briefcase" data-title="工作" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 9Q3 7 5 7H19Q21 7 21 9V18Q21 20 19 20H5Q3 20 3 18ZM8 7V5Q8 3 10 3H14Q16 3 16 5V7M3 12Q12 16 21 12M12 13V16"/></symbol>
  <symbol id="session-icon-bulb" data-group="常用" data-icon="bulb" data-title="灵感" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M9 17C9 14 5 13 5 9A7 7 0 0 1 19 9C19 13 15 14 15 17ZM10 21H14"/></symbol>
  <symbol id="session-icon-chart" data-group="常用" data-icon="chart" data-title="分析" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M4 4V20H21M8 15V11M13 15V5M18 15V8"/></symbol>
  <symbol id="session-icon-star" data-group="常用" data-icon="star" data-title="星标" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M12 2.5L15 9L22 9.7L16.8 14.4L18.2 21.2L12 17.7L5.8 21.2L7.2 14.4L2 9.7L9 9Z"/></symbol>
  <symbol id="session-icon-home" data-group="常用" data-icon="home" data-title="家庭" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 11L12 3L21 11M5 10V21H10V15H14V21H19V10"/></symbol>
  <symbol id="session-icon-person" data-group="常用" data-icon="person" data-title="个人" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M16 7A4 4 0 1 1 8 7A4 4 0 1 1 16 7ZM4 21V19Q4 14 12 14T20 19V21"/></symbol>
  <symbol id="session-icon-team" data-group="常用" data-icon="team" data-title="团队" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M13 8A3.5 3.5 0 1 1 6 8A3.5 3.5 0 1 1 13 8ZM2 20Q2 14 9.5 14T17 20M16 5Q21 8 16 11M18 14Q22 15 22 20"/></symbol>
  <symbol id="session-icon-heart" data-group="常用" data-icon="heart" data-title="喜爱" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M12 21L4 13C-2 6 7 0 12 7C17 0 26 6 20 13Z"/></symbol>
  <symbol id="session-icon-pin" data-group="常用" data-icon="pin" data-title="置顶" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M9 3H19V5L16 7V12L19 15H5L8 12V7L5 5V3ZM12 15V22"/></symbol>
  <symbol id="session-icon-bookmark" data-group="常用" data-icon="bookmark" data-title="收藏" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M6 3H18V21L12 17L6 21Z"/></symbol>
  <symbol id="session-icon-flag" data-group="常用" data-icon="flag" data-title="目标" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M5 22V4Q9 1 13 4T21 4V14Q17 17 13 14T5 14"/></symbol>
  <symbol id="session-icon-tag" data-group="常用" data-icon="tag" data-title="标签" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 3H12L21 12L12 21L3 12ZM9 7.5A1.5 1.5 0 1 1 6 7.5A1.5 1.5 0 1 1 9 7.5Z"/></symbol>
  <symbol id="session-icon-check" data-group="常用" data-icon="check" data-title="完成" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M21 12A9 9 0 1 1 3 12A9 9 0 1 1 21 12ZM8 12L11 15L16 9"/></symbol>
  <symbol id="session-icon-clock" data-group="常用" data-icon="clock" data-title="时间" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M21 12A9 9 0 1 1 3 12A9 9 0 1 1 21 12ZM12 6V12L16 14"/></symbol>
  <symbol id="session-icon-bell" data-group="常用" data-icon="bell" data-title="提醒" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M5 10A7 7 0 1 1 19 10V14L21 17H3L5 14ZM10 20Q12 23 14 20"/></symbol>
  <symbol id="session-icon-search" data-group="常用" data-icon="search" data-title="查找" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M17 10A7 7 0 1 1 3 10A7 7 0 1 1 17 10ZM15 15L22 22"/></symbol>
  <symbol id="session-icon-mail" data-group="常用" data-icon="mail" data-title="邮件" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 5H21V19H3ZM3 6L12 13L21 6"/></symbol>
  <symbol id="session-icon-send" data-group="常用" data-icon="send" data-title="发送" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M2 10L22 2L14 22L10 14ZM10 14L22 2"/></symbol>
  <symbol id="session-icon-lock" data-group="常用" data-icon="lock" data-title="私人" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M5 10H19V21H5ZM8 10V7A4 4 0 0 1 16 7V10M12 14V17"/></symbol>
  <symbol id="session-icon-bolt" data-group="常用" data-icon="bolt" data-title="快速" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M14 2L4 14H11L10 22L20 10H13Z"/></symbol>
  <symbol id="session-icon-calendar" data-group="办公" data-icon="calendar" data-title="日程" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 5H21V21H3ZM3 10H21M8 3V7M16 3V7M7 14H9M13 14H16M7 17H9"/></symbol>
  <symbol id="session-icon-todo" data-group="办公" data-icon="todo" data-title="待办" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M4 5L6 7L9 3M12 5H21M4 12L6 14L9 10M12 12H21M4 19L6 21L9 17M12 19H21"/></symbol>
  <symbol id="session-icon-clipboard" data-group="办公" data-icon="clipboard" data-title="记录" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M8 5H5V21H19V5H16M8 3H16V7H8ZM9 12H15M9 16H13"/></symbol>
  <symbol id="session-icon-file" data-group="办公" data-icon="file" data-title="文档" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M5 3H14L19 8V21H5ZM14 3V8H19M9 12H15M9 16H14"/></symbol>
  <symbol id="session-icon-report" data-group="办公" data-icon="report" data-title="报告" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M4 3H20V21H4ZM8 8H16M8 17V14M12 17V11M16 17V13"/></symbol>
  <symbol id="session-icon-sheet" data-group="办公" data-icon="sheet" data-title="表格" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 4H21V20H3ZM3 9H21M3 14H21M9 9V20M15 9V20"/></symbol>
  <symbol id="session-icon-slides" data-group="办公" data-icon="slides" data-title="演示" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M2 4H22M4 4V16H20V4M12 16V21M8 21H16M8 12L11 9L14 11L17 8"/></symbol>
  <symbol id="session-icon-note" data-group="办公" data-icon="note" data-title="便签" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M4 3H20V15L14 21H4ZM14 21V15H20M8 8H16M8 12H12"/></symbol>
  <symbol id="session-icon-archive" data-group="办公" data-icon="archive" data-title="归档" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 4H21V9H3ZM5 9V20H19V9M10 13H14"/></symbol>
  <symbol id="session-icon-inbox" data-group="办公" data-icon="inbox" data-title="收件箱" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 13L6 4H18L21 13V20H3ZM3 13H8L10 16H14L16 13H21"/></symbol>
  <symbol id="session-icon-clip" data-group="办公" data-icon="clip" data-title="附件" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M9 12L14 7A2 2 0 0 1 17 10L9 18A4 4 0 0 1 3 12L12 3A6 6 0 0 1 21 12L11 22"/></symbol>
  <symbol id="session-icon-pencil" data-group="办公" data-icon="pencil" data-title="撰写" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M4 16L16 4Q18 2 20 4T20 8L8 20L3 21ZM14 6L18 10"/></symbol>
  <symbol id="session-icon-building" data-group="办公" data-icon="building" data-title="公司" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M4 21V3H16V21M16 9H20V21M2 21H22M8 7H9M12 7H13M8 11H9M12 11H13M9 21V16H12V21"/></symbol>
  <symbol id="session-icon-badge" data-group="办公" data-icon="badge" data-title="名片" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 5H21V19H3ZM11 10A2 2 0 1 1 7 10A2 2 0 1 1 11 10ZM6 16Q9 11 12 16M15 10H18M15 14H18"/></symbol>
  <symbol id="session-icon-phone" data-group="办公" data-icon="phone" data-title="电话" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M5 3H9L11 8L8 11Q10 15 14 16L17 13L21 15V19Q21 22 17 21Q5 18 3 7Q2 3 5 3Z"/></symbol>
  <symbol id="session-icon-target" data-group="办公" data-icon="target" data-title="业绩" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M21 12A9 9 0 1 1 3 12A9 9 0 1 1 21 12ZM17 12A5 5 0 1 1 7 12A5 5 0 1 1 17 12ZM12 11.6V12.4"/></symbol>
  <symbol id="session-icon-trend" data-group="办公" data-icon="trend" data-title="增长" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 18L10 11L14 15L21 6M14 6H21V13"/></symbol>
  <symbol id="session-icon-pie" data-group="办公" data-icon="pie" data-title="统计" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M10 3A9 9 0 1 0 21 14H10ZM14 3V10H21A8 8 0 0 0 14 3Z"/></symbol>
  <symbol id="session-icon-wallet" data-group="办公" data-icon="wallet" data-title="预算" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M20 8V4L5 6Q3 6 3 9V18Q3 20 5 20H20V16M4 9H20V12M21 12H16A2 2 0 0 0 16 16H21Z"/></symbol>
  <symbol id="session-icon-receipt" data-group="办公" data-icon="receipt" data-title="票据" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M5 3L8 5L12 3L16 5L19 3V21L16 19L12 21L8 19L5 21ZM9 9H15M9 13H15"/></symbol>
  <symbol id="session-icon-calculator" data-group="办公" data-icon="calculator" data-title="计算" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M5 2H19V22H5ZM8 6H16V9H8ZM9 13H9.3M12 13H12.3M15 13H15.3M9 17H9.3M12 17H12.3M15 17H15.3"/></symbol>
  <symbol id="session-icon-box" data-group="办公" data-icon="box" data-title="交付" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 7L12 2L21 7V17L12 22L3 17ZM3 7L12 12L21 7M12 12V22M7.5 4.5L16.5 9.5"/></symbol>
  <symbol id="session-icon-printer" data-group="办公" data-icon="printer" data-title="打印" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M6 8V3H18V8M6 17H3V8H21V17H18M6 14H18V21H6ZM17 11H18"/></symbol>
  <symbol id="session-icon-meeting" data-group="办公" data-icon="meeting" data-title="会议" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 6H15V18H3ZM15 10L21 7V17L15 14"/></symbol>
  <symbol id="session-icon-terminal" data-group="技术" data-icon="terminal" data-title="命令行" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 5H21V19H3ZM7 9L10 12L7 15M13 15H17"/></symbol>
  <symbol id="session-icon-chip" data-group="技术" data-icon="chip" data-title="芯片" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M5 5H19V19H5ZM9 9H15V15H9ZM9 2V5M15 2V5M9 19V22M15 19V22M2 9H5M2 15H5M19 9H22M19 15H22"/></symbol>
  <symbol id="session-icon-robot" data-group="技术" data-icon="robot" data-title="机器人" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M4 7H20V20H4ZM12 7V3M10 3H14M2 12V16M22 12V16M9 11V13M15 11V13M9 16H15"/></symbol>
  <symbol id="session-icon-database" data-group="技术" data-icon="database" data-title="数据库" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M4 6A8 3 0 1 0 20 6A8 3 0 1 0 4 6ZM4 6V18A8 3 0 0 0 20 18V6M4 12A8 3 0 0 0 20 12"/></symbol>
  <symbol id="session-icon-server" data-group="技术" data-icon="server" data-title="服务器" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 4H21V10H3ZM3 14H21V20H3ZM7 7H8M7 17H8"/></symbol>
  <symbol id="session-icon-monitor" data-group="技术" data-icon="monitor" data-title="电脑" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 4H21V17H3ZM12 17V20M8 21H16"/></symbol>
  <symbol id="session-icon-mobile" data-group="技术" data-icon="mobile" data-title="手机" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M7 2H17Q19 2 19 4V20Q19 22 17 22H7Q5 22 5 20V4Q5 2 7 2ZM10 5H14M11 19H13"/></symbol>
  <symbol id="session-icon-cloud" data-group="技术" data-icon="cloud" data-title="云端" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M7 18A5 5 0 1 1 7 8A6.5 6.5 0 0 1 19 10A4 4 0 0 1 18 18Z"/></symbol>
  <symbol id="session-icon-globe" data-group="技术" data-icon="globe" data-title="网络" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M21 12A9 9 0 1 1 3 12A9 9 0 1 1 21 12ZM3 12H21M12 3Q4 12 12 21Q20 12 12 3"/></symbol>
  <symbol id="session-icon-wifi" data-group="技术" data-icon="wifi" data-title="无线" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M2 8Q12 0 22 8M5 12Q12 6 19 12M8 16Q12 12 16 16M12 19V19.3"/></symbol>
  <symbol id="session-icon-link" data-group="技术" data-icon="link" data-title="链接" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M10 7L13 4A5 5 0 0 1 20 11L17 14M7 10L4 13A5 5 0 0 0 11 20L14 17M8 16L16 8"/></symbol>
  <symbol id="session-icon-branch" data-group="技术" data-icon="branch" data-title="分支" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M8 5A2 2 0 1 1 4 5A2 2 0 1 1 8 5ZM6 7V17M8 19A2 2 0 1 1 4 19A2 2 0 1 1 8 19ZM20 5A2 2 0 1 1 16 5A2 2 0 1 1 20 5ZM18 7Q18 14 6 14"/></symbol>
  <symbol id="session-icon-layers" data-group="技术" data-icon="layers" data-title="图层" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M2 8L12 3L22 8L12 13ZM2 12L12 17L22 12M2 16L12 21L22 16"/></symbol>
  <symbol id="session-icon-bug" data-group="技术" data-icon="bug" data-title="排错" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M7 11Q7 7 12 7T17 11V16A5 5 0 0 1 7 16ZM9 7L7 3M15 7L17 3M7 11L3 8M7 14H2M7 17L3 20M17 11L21 8M17 14H22M17 17L21 20M12 12V20"/></symbol>
  <symbol id="session-icon-shield" data-group="技术" data-icon="shield" data-title="防护" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M12 2L20 6V12Q20 18 12 22Q4 18 4 12V6ZM8 12L11 15L16 9"/></symbol>
  <symbol id="session-icon-key" data-group="技术" data-icon="key" data-title="密钥" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M12 10A5 5 0 1 0 14 14L21 7V3H17V6H14V8Z"/></symbol>
  <symbol id="session-icon-gear" data-group="技术" data-icon="gear" data-title="设置" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M9 5L10 2H14L15 5L18 6L20 8L19 11L21 14L19 17L16 18L14 22H10L8 18L5 17L3 14L5 11L4 8L6 6ZM16 12A4 4 0 1 1 8 12A4 4 0 1 1 16 12Z"/></symbol>
  <symbol id="session-icon-tool" data-group="技术" data-icon="tool" data-title="工具" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M14 3Q8 4 10 11L3 18Q2 22 6 21L13 14Q20 16 21 9L17 11L13 7L15 3Z"/></symbol>
  <symbol id="session-icon-plug" data-group="技术" data-icon="plug" data-title="接口" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M6 8H18V12A6 6 0 0 1 6 12ZM9 8V3M15 8V3M12 18V22"/></symbol>
  <symbol id="session-icon-flask" data-group="技术" data-icon="flask" data-title="测试" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M8 3H16M10 3V9L4 19Q3 21 6 21H18Q21 21 20 19L14 9V3M8 13H16"/></symbol>
  <symbol id="session-icon-pulse" data-group="技术" data-icon="pulse" data-title="监测" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M2 12H7L10 4L14 20L17 12H22"/></symbol>
  <symbol id="session-icon-network" data-group="技术" data-icon="network" data-title="节点" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M9 3H15V9H9ZM3 15H9V21H3ZM15 15H21V21H15ZM12 9V12M6 15V12H18V15"/></symbol>
  <symbol id="session-icon-rocket" data-group="技术" data-icon="rocket" data-title="发布" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M7 12Q10 3 21 3Q21 14 12 17ZM8 10L4 11L2 15L8 14M14 16L13 20L9 22L10 16M15 9L15 9.2M7 17L4 20"/></symbol>
  <symbol id="session-icon-keyboard" data-group="技术" data-icon="keyboard" data-title="键盘" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M2 5H22V19H2ZM6 9H6.5M10 9H10.5M14 9H14.5M18 9H18.5M6 12H6.5M10 12H10.5M14 12H14.5M18 12H18.5M8 15H16"/></symbol>
  <symbol id="session-icon-palette" data-group="创作" data-icon="palette" data-title="调色" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M21 11Q21 16 16 15Q11 14 14 19Q15 22 10 21A9 9 0 1 1 21 11ZM7 10H7.5M11 7H11.5M16 9H16.5M7 15H7.5"/></symbol>
  <symbol id="session-icon-brush" data-group="创作" data-icon="brush" data-title="画笔" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M8 13L18 3Q22 1 21 5L12 16ZM12 16Q12 22 3 21Q5 19 5 16Q5 13 8 13"/></symbol>
  <symbol id="session-icon-image" data-group="创作" data-icon="image" data-title="图片" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 4H21V20H3ZM3 17L9 11L14 16L17 13L21 17M17 9A1.5 1.5 0 1 1 14 9A1.5 1.5 0 1 1 17 9Z"/></symbol>
  <symbol id="session-icon-camera" data-group="创作" data-icon="camera" data-title="摄影" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 7H8L10 4H14L16 7H21V20H3ZM16 13A4 4 0 1 1 8 13A4 4 0 1 1 16 13Z"/></symbol>
  <symbol id="session-icon-film" data-group="创作" data-icon="film" data-title="电影" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 4H21V20H3ZM7 4V20M17 4V20M3 9H7M3 15H7M17 9H21M17 15H21M7 12H17"/></symbol>
  <symbol id="session-icon-play" data-group="创作" data-icon="play" data-title="播放" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M21 12A9 9 0 1 1 3 12A9 9 0 1 1 21 12ZM10 8L16 12L10 16Z"/></symbol>
  <symbol id="session-icon-music" data-group="创作" data-icon="music" data-title="音乐" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M9 17V5L20 3V15M9 9L20 7M9 17A3 3 0 1 1 3 17A3 3 0 1 1 9 17ZM20 15A3 3 0 1 1 14 15A3 3 0 1 1 20 15Z"/></symbol>
  <symbol id="session-icon-mic" data-group="创作" data-icon="mic" data-title="录音" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M9 6A3 3 0 0 1 15 6V12A3 3 0 0 1 9 12ZM5 11A7 7 0 0 0 19 11M12 18V21M9 21H15"/></symbol>
  <symbol id="session-icon-headset" data-group="创作" data-icon="headset" data-title="耳机" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 15V12A9 9 0 0 1 21 12V15M3 13H8V20H5Q3 20 3 18ZM21 13H16V20H19Q21 20 21 18Z"/></symbol>
  <symbol id="session-icon-wave" data-group="创作" data-icon="wave" data-title="音频" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 10V14M7 6V18M11 2V22M15 8V16M19 5V19M22 10V14"/></symbol>
  <symbol id="session-icon-pen" data-group="创作" data-icon="pen" data-title="钢笔" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 21L6 8L14 5L19 10L16 18ZM14 5L17 2L22 7L19 10M3 21L10 14M13.5 12A2 2 0 1 1 9.5 12A2 2 0 1 1 13.5 12Z"/></symbol>
  <symbol id="session-icon-feather" data-group="创作" data-icon="feather" data-title="随笔" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 21L15 9M7 17V10L13 4A5 5 0 1 1 20 11L14 17ZM11 13H18"/></symbol>
  <symbol id="session-icon-type" data-group="创作" data-icon="type" data-title="文字" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M4 8V4H20V8M12 4V20M8 20H16"/></symbol>
  <symbol id="session-icon-layout" data-group="创作" data-icon="layout" data-title="排版" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 4H21V20H3ZM3 9H21M10 9V20"/></symbol>
  <symbol id="session-icon-scissors" data-group="创作" data-icon="scissors" data-title="剪辑" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M10 7A3.5 3.5 0 1 1 3 7A3.5 3.5 0 1 1 10 7ZM10 17A3.5 3.5 0 1 1 3 17A3.5 3.5 0 1 1 10 17ZM9 9L21 20M9 15L21 4"/></symbol>
  <symbol id="session-icon-crop" data-group="创作" data-icon="crop" data-title="裁剪" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M6 2V18H22M2 6H18V22M9 15L21 3"/></symbol>
  <symbol id="session-icon-cube" data-group="创作" data-icon="cube" data-title="三维" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M12 2L21 7V17L12 22L3 17V7ZM3 17L12 12L21 17M12 12V2"/></symbol>
  <symbol id="session-icon-shapes" data-group="创作" data-icon="shapes" data-title="图形" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 11L8 3L13 11ZM3 15H10V22H3ZM22 17A4 4 0 1 1 14 17A4 4 0 1 1 22 17Z"/></symbol>
  <symbol id="session-icon-wand" data-group="创作" data-icon="wand" data-title="特效" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 18L15 6L18 9L6 21ZM12 9L15 12M6 3V9M3 6H9M19 13V19M16 16H22"/></symbol>
  <symbol id="session-icon-rainbow" data-group="创作" data-icon="rainbow" data-title="彩虹" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M2 18V15A10 10 0 0 1 22 15V18M6 18V15A6 6 0 0 1 18 15V18M10 18V15A2 2 0 0 1 14 15V18"/></symbol>
  <symbol id="session-icon-game" data-group="创作" data-icon="game" data-title="游戏" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M8 6H16Q20 6 21 12L22 17Q22 21 18 18L15 15H9L6 18Q2 21 2 17L3 12Q4 6 8 6ZM6 11H10M8 9V13M15 12H15.3M18 10H18.3"/></symbol>
  <symbol id="session-icon-megaphone" data-group="创作" data-icon="megaphone" data-title="发布宣传" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 10H8L20 4V19L8 14H3ZM8 10V14L10 21H6L5 14"/></symbol>
  <symbol id="session-icon-frame" data-group="创作" data-icon="frame" data-title="画布" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M4 3H20V21H4ZM8 7H16V17H8Z"/></symbol>
  <symbol id="session-icon-gem" data-group="创作" data-icon="gem" data-title="作品" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M2 9L7 4H17L22 9L12 21ZM2 9H22M12 21L8 9L11 4M12 21L16 9L13 4"/></symbol>
  <symbol id="session-icon-sun" data-group="生活" data-icon="sun" data-title="白天" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M17 12A5 5 0 1 1 7 12A5 5 0 1 1 17 12ZM12 2V4M12 20V22M2 12H4M20 12H22M5 5L6.5 6.5M17.5 17.5L19 19M19 5L17.5 6.5M6.5 17.5L5 19"/></symbol>
  <symbol id="session-icon-moon" data-group="生活" data-icon="moon" data-title="夜晚" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M21 14A9 9 0 1 1 10 3A8 8 0 0 0 21 14Z"/></symbol>
  <symbol id="session-icon-leaf" data-group="生活" data-icon="leaf" data-title="自然" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M5 19Q1 8 12 6Q18 5 21 2Q23 23 5 19ZM3 22L15 10"/></symbol>
  <symbol id="session-icon-flower" data-group="生活" data-icon="flower" data-title="花卉" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M12 6C18 -3 24 9 18 12C26 17 15 25 12 18C6 26 -2 15 6 12C-2 6 9 -1 12 6ZM15 12A3 3 0 1 1 9 12A3 3 0 1 1 15 12Z"/></symbol>
  <symbol id="session-icon-mountain" data-group="生活" data-icon="mountain" data-title="户外" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M2 20L10 4L15 14L18 9L23 20ZM7 10L10 12L13 10"/></symbol>
  <symbol id="session-icon-coffee" data-group="生活" data-icon="coffee" data-title="咖啡" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M4 9H17V15Q17 20 12 20H9Q4 20 4 15ZM17 10Q22 9 22 13Q22 16 17 16M7 3V6M11 3V6M15 3V6"/></symbol>
  <symbol id="session-icon-meal" data-group="生活" data-icon="meal" data-title="美食" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M4 3V8Q4 12 8 12T12 8V3M8 3V21M19 21V3Q15 6 15 14H19"/></symbol>
  <symbol id="session-icon-cake" data-group="生活" data-icon="cake" data-title="生日" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 11H21V20H3ZM3 14Q6 18 9 14Q12 18 15 14Q18 18 21 14M8 11V7M16 11V7M12 11V6M12 3V4"/></symbol>
  <symbol id="session-icon-gift" data-group="生活" data-icon="gift" data-title="礼物" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 8H21V12H3ZM5 12V21H19V12M12 8V21M12 8C3 8 6 -2 12 8C18 -2 21 8 12 8"/></symbol>
  <symbol id="session-icon-shop" data-group="生活" data-icon="shop" data-title="购物" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M4 7H20L21 21H3ZM8 10V6A4 4 0 1 1 16 6V10"/></symbol>
  <symbol id="session-icon-paw" data-group="生活" data-icon="paw" data-title="宠物" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M5 16Q12 5 19 16Q22 23 12 20Q2 23 5 16ZM5 10A1.5 2 0 1 1 2 10A1.5 2 0 1 1 5 10ZM11 6A2 3 0 1 1 7 6A2 3 0 1 1 11 6ZM17 6A2 3 0 1 1 13 6A2 3 0 1 1 17 6ZM22 10A1.5 2 0 1 1 19 10A1.5 2 0 1 1 22 10Z"/></symbol>
  <symbol id="session-icon-cat" data-group="生活" data-icon="cat" data-title="猫咪" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M4 11L4 3L10 7H14L20 3V11Q24 21 12 21Q0 21 4 11ZM8 12V13M16 12V13M11 16L12 17L13 16"/></symbol>
  <symbol id="session-icon-travel" data-group="生活" data-icon="travel" data-title="旅行" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 12L10 10L11 4Q12 1 13 4L14 10L21 12V15L14 14V18L17 21H7L10 18V14L3 15Z"/></symbol>
  <symbol id="session-icon-map" data-group="生活" data-icon="map" data-title="地图" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 6L9 3L15 6L21 3V18L15 21L9 18L3 21ZM9 3V18M15 6V21"/></symbol>
  <symbol id="session-icon-location" data-group="生活" data-icon="location" data-title="地点" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M12 22Q4 14 4 10A8 8 0 1 1 20 10Q20 14 12 22ZM15 10A3 3 0 1 1 9 10A3 3 0 1 1 15 10Z"/></symbol>
  <symbol id="session-icon-car" data-group="生活" data-icon="car" data-title="汽车" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M3 11L6 5H18L21 11V18H3ZM3 11H21M7 14H8M16 14H17M6 18V20M18 18V20"/></symbol>
  <symbol id="session-icon-train" data-group="生活" data-icon="train" data-title="火车" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M5 5Q5 3 12 3T19 5V17H5ZM5 11H19M12 4V11M8 14H8.5M16 14H16.5M8 17L5 21M16 17L19 21M7 20H17"/></symbol>
  <symbol id="session-icon-bike" data-group="生活" data-icon="bike" data-title="骑行" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M9 16A3.5 3.5 0 1 1 2 16A3.5 3.5 0 1 1 9 16ZM22 16A3.5 3.5 0 1 1 15 16A3.5 3.5 0 1 1 22 16ZM5 16L10 9H16L12 16L9 7M7 7H11M19 16L15 4H19"/></symbol>
  <symbol id="session-icon-ball" data-group="生活" data-icon="ball" data-title="运动" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M21 12A9 9 0 1 1 3 12A9 9 0 1 1 21 12ZM3 12H21M12 3V21M6 6Q13 12 6 18M18 6Q11 12 18 18"/></symbol>
  <symbol id="session-icon-medal" data-group="生活" data-icon="medal" data-title="成就" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M18 15A6 6 0 1 1 6 15A6 6 0 1 1 18 15ZM8 10L3 3H9L13 9M15 10L21 3H15L12 7M12 13V17"/></symbol>
  <symbol id="session-icon-study" data-group="生活" data-icon="study" data-title="学习" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M2 9L12 4L22 9L12 14ZM6 11V17Q12 21 18 17V11M22 9V16"/></symbol>
  <symbol id="session-icon-health" data-group="生活" data-icon="health" data-title="健康" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M9 3H15V9H21V15H15V21H9V15H3V9H9Z"/></symbol>
  <symbol id="session-icon-anchor" data-group="生活" data-icon="anchor" data-title="航行" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M15 6A3 3 0 1 1 9 6A3 3 0 1 1 15 6ZM12 9V21M7 12H17M3 15Q12 27 21 15M3 19V15H7M17 15H21V19"/></symbol>
  <symbol id="session-icon-compass" data-group="生活" data-icon="compass" data-title="指南" viewBox="0 0 24 24"><path fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round" stroke-linecap="round" d="M21 12A9 9 0 1 1 3 12A9 9 0 1 1 21 12ZM16 8L14 14L8 16L10 10Z"/></symbol>
  <!-- Material Icon Theme 5.41.0
The MIT License (MIT)
Copyright (c) 2025 Material Extensions

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
-->
  <symbol id="file-icon-adobe-illustrator" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="ai ait"><rect width="28" height="28" x="2" y="2" fill="#795548" rx="4" /><path fill="#ffb74d" d="M20.988 9.999a.96.96 0 0 1-.687-.269 1 1 0 0 1-.263-.704.9.9 0 0 1 .278-.681 1 1 0 0 1 .687-.268.93.93 0 0 1 .703.268 1.046 1.046 0 0 1-.015 1.385.9.9 0 0 1-.703.268M20 12h2v10h-2zm-5.63-1.98-.01-.02h-2.08a.12.12 0 0 0-.1.13 4.5 4.5 0 0 1-.06.74c-.05.13-.08.26-.12.37l-.27.78L8 22h2.14l.75-2h5.24l.79 2h2.16zM11.64 18l1.8-4.84.01.04.02.04L14.95 17l.39 1z" /></symbol>
  <symbol id="file-icon-adobe-photoshop" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="psb psd psdt"><rect width="28" height="28" x="2" y="2" fill="#455a64" rx="4" /><path fill="#64b5f6" d="M23.744 14.716a3.7 3.7 0 0 0-1.066-.408 5.4 5.4 0 0 0-1.245-.157 2.1 2.1 0 0 0-.666.085.57.57 0 0 0-.345.24.7.7 0 0 0-.089.324.56.56 0 0 0 .111.313 1.3 1.3 0 0 0 .378.324q.386.217.79.397a7.8 7.8 0 0 1 1.71.877 2.7 2.7 0 0 1 .878.998 2.8 2.8 0 0 1 .256 1.238 2.96 2.96 0 0 1-.434 1.599 2.83 2.83 0 0 1-1.244 1.07 4.75 4.75 0 0 1-2.011.384 7 7 0 0 1-1.511-.156 4.2 4.2 0 0 1-1.134-.385.24.24 0 0 1-.122-.228v-2.092a.14.14 0 0 1 .044-.108c.034-.024.067-.012.1.012a4.6 4.6 0 0 0 1.378.59 4.8 4.8 0 0 0 1.311.18 2 2 0 0 0 .923-.169.56.56 0 0 0 .3-.505.65.65 0 0 0-.267-.48 4.6 4.6 0 0 0-1.089-.565 6.6 6.6 0 0 1-1.578-.866 3 3 0 0 1-.844-1.021 2.76 2.76 0 0 1-.256-1.226 3 3 0 0 1 .378-1.455 2.8 2.8 0 0 1 1.167-1.105A4 4 0 0 1 21.533 12a9 9 0 0 1 1.378.108 3.7 3.7 0 0 1 .956.277.2.2 0 0 1 .11.108.7.7 0 0 1 .023.144v1.96a.15.15 0 0 1-.056.12.28.28 0 0 1-.2 0M12.38 10H9.99v-.03h-2v12h2V18h2.39A3.62 3.62 0 0 0 16 14.38v-.76A3.62 3.62 0 0 0 12.38 10M14 14.38A1.626 1.626 0 0 1 12.38 16H9.99v-4h2.39A1.626 1.626 0 0 1 14 13.62Z" /></symbol>
  <symbol id="file-icon-android" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="apk dex smali" data-filenames="androidmanifest.xml"><rect width="4" height="10" x="2" y="12" fill="#8bc34a" rx="2" /><rect width="4" height="10" x="26" y="12" fill="#8bc34a" rx="2" /><path fill="#8bc34a" d="M8 12h16v12H8zm2 12h4v4a2 2 0 0 1-2 2 2 2 0 0 1-2-2zm8 0h4v4a2 2 0 0 1-2 2 2 2 0 0 1-2-2zm3.545-19.759 2.12-2.12A1 1 0 0 0 22.251.707l-2.326 2.326a7.97 7.97 0 0 0-7.85 0L9.75.707a1 1 0 1 0-1.414 1.414l2.12 2.12A7.97 7.97 0 0 0 8 10h16a7.97 7.97 0 0 0-2.455-5.759M14 8h-2V6h2Zm6 0h-2V6h2Z" /></symbol>
  <symbol id="file-icon-angular" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="module.js module.ts ng-template" data-filenames=".angular-cli.json angular-cli.json angular.json ng-package.json"><path fill="#e53935" d="M9.87 2.5 3.022 5.666l.645 10.178zm4.26 0 6.202 13.344.645-10.178zM12 7.563l-2.451 5.964h4.906zm-3.73 8.959-.954 2.308L12 21.5l4.683-2.67-.953-2.308z" /></symbol>
  <symbol id="file-icon-asciidoc" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="ad adoc asciidoc"><path fill="#0097a7" d="M4 18V8l5.39 10Zm0 4v3.67A2.33 2.33 0 0 0 6.33 28h8.9l-3.496-6Zm12.444 0 3.177 5.444A11.88 11.88 0 0 0 26.448 22Zm11.419-4A15 15 0 0 0 28 16 12 12 0 0 0 16 4L6 3.995q-.08 0-.158.005L14 18Z" /></symbol>
  <symbol id="file-icon-assembly" viewBox="0 0 16 16" stroke="none" fill="#000" data-extensions="a51 aea agc ags argus asm binsource inc mitigus ms nasm s"><path fill="#ff6e40" d="M2 1a1 1 0 0 0-1 1v12a1 1 0 0 0 1 1h2v-1H2V2h2V1Zm10 0v1h2v12h-2v1h2a1 1 0 0 0 1-1V2a1 1 0 0 0-1-1ZM6 3c0 1 0 1-1 1v1h1v2h1V3Zm3 0a1 1 0 0 0-1 1v2a1 1 0 0 0 1 1h1a1 1 0 0 0 1-1V4a1 1 0 0 0-1-1Zm0 1h1v2H9ZM6 9a1 1 0 0 0-1 1v2a1 1 0 0 0 1 1h1a1 1 0 0 0 1-1v-2a1 1 0 0 0-1-1Zm4 0c0 1 0 1-1 1v1h1v2h1V9Zm-4 1h1v2H6Z" /></symbol>
  <symbol id="file-icon-astro" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="astro"><path fill="#7c4dff" d="M12.106 25.849c-1.262-1.156-1.63-3.586-1.105-5.346a5.18 5.18 0 0 0 3.484 1.66 9.68 9.68 0 0 0 5.882-.734c.215-.106.413-.247.648-.39a3.5 3.5 0 0 1 .16 1.555 4.26 4.26 0 0 1-1.798 3.021c-.404.3-.832.569-1.25.852a2.613 2.613 0 0 0-1.15 3.372l.048.161a3.4 3.4 0 0 1-1.5-1.285 3.6 3.6 0 0 1-.578-1.962 9 9 0 0 0-.05-1.037c-.114-.831-.504-1.204-1.238-1.225a1.45 1.45 0 0 0-1.507 1.18c-.012.056-.028.112-.046.178M4.901 20a17.75 17.75 0 0 1 7.4-2l2.913-8.38a.765.765 0 0 1 1.527 0L19.7 18a14.24 14.24 0 0 1 7.399 2S20.704 2.877 20.692 2.842C20.51 2.33 20.202 2 19.787 2h-7.619c-.415 0-.71.33-.904.842z" /></symbol>
  <symbol id="file-icon-audio" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="8svx aa aac aax ac3 aif aiff alac amr ape caf cda cdr dss ec3 efs enc flac flp gsm it m3u m3u8 m4a m4b m4p m4r mid mka mmf mod mp3 mpc mscz mtm mui musx mxl nsa ogg opus pkf qcp ra rf64 rip sdt sesx sf2 stap tg voc vqf wav weba wfp wma wpl wproj wv"><path fill="#ef5350" d="M16 2a14 14 0 1 0 14 14A14 14 0 0 0 16 2m6 10h-4v8a4 4 0 1 1-4-4 3.96 3.96 0 0 1 2 .555V8h6Z" /></symbol>
  <symbol id="file-icon-babel" viewBox="0 0 24 24" stroke="none" fill="#000" data-filenames=".babel-plugin-macrosrc .babel-plugin-macrosrc.cjs .babel-plugin-macrosrc.cts .babel-plugin-macrosrc.js .babel-plugin-macrosrc.json .babel-plugin-macrosrc.json5 .babel-plugin-macrosrc.jsonc .babel-plugin-macrosrc.mjs .babel-plugin-macrosrc.mts .babel-plugin-macrosrc.toml .babel-plugin-macrosrc.ts .babel-plugin-macrosrc.yaml .babel-plugin-macrosrc.yml .babelrc .babelrc.cjs .babelrc.cts .babelrc.js .babelrc.json .babelrc.json5 .babelrc.jsonc .babelrc.mjs .babelrc.mts .babelrc.toml .babelrc.ts .babelrc.yaml .babelrc.yml babel-plugin-macros.config.cjs babel-plugin-macros.config.cts babel-plugin-macros.config.js babel-plugin-macros.config.json babel-plugin-macros.config.json5 babel-plugin-macros.config.jsonc babel-plugin-macros.config.mjs babel-plugin-macros.config.mts babel-plugin-macros.config.toml babel-plugin-macros.config.ts babel-plugin-macros.config.yaml babel-plugin-macros.config.yml babel-transform.js babel.config.cjs babel.config.cts babel.config.js babel.config.json babel.config.json5 babel.config.jsonc babel.config.mjs babel.config.mts babel.config.toml babel.config.ts babel.config.yaml babel.config.yml"><path fill="#fdd835" d="M18.23 11.21q-.045-.24-1.32-1.65c-.02-.19.29-.45.9-.8l1.74-1.55c.39-.5.62-1.28.69-2.38l-.02-.26c-.07-.78-.63-1.4-1.69-1.89-.63-.42-1.76-.65-3.38-.68-1.35.11-3.11.59-5.28 1.43-.6.43-1.28.86-2.04 1.28l.01.14.21-.08c.08-.01.13.03.14.11l.13-.07.07-.01.01.06c0 .07-.47.44-1.76 1.35l-.06.12c-.31.02-.61.25-.91.67l.08.12.25-.09.18.24c.32-.33.66-.62 1.03-.87.19.05.29.11.44.16 1.02-.75 2.03-1.3 3.04-1.64l.01.14c-.2.27-.32.42-.38.42l.1.23c.01.19-2.55 7-6.66 14.44l.08.19c.35-.08.58-.17.75-.26l.01.13.4-.03-.67 1.76.14.06c.57-.64 1-1.29 1.3-1.88 1.67-.49 2.94-.97 3.82-1.44.88-.08 1.56-.31 2.02-.7l.92-.47c1.27-.98 2.22-1.67 2.87-2.08 1.33-.98 2.2-1.93 2.6-2.85zm-3.46 2.31L13 14.91c-1.29.85-2 1.3-2.09 1.3-2.07 1.13-3.36 1.72-3.86 1.76l-.05.01c.04-.23.96-2.12 2.75-5.67.78-.06 2.02-.43 3.71-1.1l.41-.03c.85-.08 1.49.09 1.91.49l.03.26c-.31.9-.67 1.44-1.04 1.59m1.09-5.78q-.27.33-1.5 1.11c-.27.03-1.27.42-3.01 1.18l-.28-.05-.01-.12c-.02-.25.09-.57.34-.95.13-.7.28-1.12.44-1.2l1.45-3.28c-.02-.22.29-.35.93-.46l.21-.02.01.18 1.16-.16c1.15-.1 1.75.14 1.8.7l.13-.02-.03-.32.15-.02c.35.19.52.4.54.68.02.18-.08.41-.29.68-.09.01-.14-.06-.15-.18l-.14.01-.03.4c-.58.87-1.01 1.31-1.27 1.34z" /></symbol>
  <symbol id="file-icon-bun" viewBox="0 0 32 32" stroke="none" fill="#000" data-filenames=".bun-version bun.lock bun.lockb bunfig.toml"><path fill="#fff8e1" d="M15.696 27.002a13.73 13.73 0 0 1-9.071-3.062 8.86 8.86 0 0 1-3.6-6.505c-.252-5.091 3.813-7.747 8.748-10.455.28-.165.537-.322.793-.48a7.8 7.8 0 0 1 3.52-1.5 2 2 0 0 1 .695.118 14.8 14.8 0 0 1 2.95 1.576c.972.6 2.182 1.348 3.707 2.173a10.14 10.14 0 0 1 5.274 6.147A8.8 8.8 0 0 1 29 17.035a8.15 8.15 0 0 1-2.525 5.959 15.6 15.6 0 0 1-10.778 4.008Z" /><path fill="#37474f" d="M16.087 6a1 1 0 0 1 .358.06l.038.013.037.012a14.5 14.5 0 0 1 2.684 1.46 72 72 0 0 0 3.767 2.205 9.17 9.17 0 0 1 4.767 5.493A8 8 0 0 1 28 17.055a7.18 7.18 0 0 1-2.234 5.233 14.6 14.6 0 0 1-10.07 3.714 12.74 12.74 0 0 1-8.415-2.816l-.027-.024-.029-.023a7.98 7.98 0 0 1-3.202-5.758c-.223-4.516 3.431-6.89 8.231-9.525l.027-.015.027-.015q.389-.231.783-.474A7.4 7.4 0 0 1 16.087 6m0-2c-1.618 0-3.248 1.19-4.795 2.103-4.52 2.481-9.56 5.41-9.267 11.376a9.9 9.9 0 0 0 3.942 7.215 14.77 14.77 0 0 0 9.73 3.308c7.122 0 14.335-4.134 14.303-10.957a9.6 9.6 0 0 0-.322-2.29 11.16 11.16 0 0 0-5.764-6.768c-3.495-1.89-5.242-3.326-6.798-3.811A3 3 0 0 0 16.086 4Z" /><path fill="#37474f" d="M19.855 20.236A.8.8 0 0 0 19.26 20h-6.514a.8.8 0 0 0-.596.236.51.51 0 0 0-.137.463 4.37 4.37 0 0 0 1.641 2.339 4.2 4.2 0 0 0 2.349.926 4.2 4.2 0 0 0 2.343-.926 4.37 4.37 0 0 0 1.642-2.339.5.5 0 0 0-.132-.463Z" /><ellipse cx="22.5" cy="18.5" fill="#f8bbd0" rx="2.5" ry="1.5" /><ellipse cx="9.5" cy="18.5" fill="#f8bbd0" rx="2.5" ry="1.5" /><circle cx="10" cy="16" r="2" fill="#37474f" /><circle cx="22" cy="16" r="2" fill="#37474f" /><path fill="#455a64" d="M9.996 18A2 2 0 1 0 8 15.996V16a2 2 0 0 0 1.996 2" /><circle cx="9" cy="15" r="1" fill="#fafafa" /><circle cx="21" cy="15" r="1" fill="#fafafa" /></symbol>
  <symbol id="file-icon-c" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="c i mi"><path fill="#0288d1" d="M19.563 22A5.57 5.57 0 0 1 14 16.437v-2.873A5.57 5.57 0 0 1 19.563 8H24V2h-4.437A11.563 11.563 0 0 0 8 13.563v2.873A11.564 11.564 0 0 0 19.563 28H24v-6Z" /></symbol>
  <symbol id="file-icon-certificate" viewBox="0 0 16 16" stroke="none" fill="#000" data-extensions="cer cert crt"><path fill="#ff5722" d="M2 2a1 1 0 0 0-1 1v7a1 1 0 0 0 1 1h6v3l2-1.25L12 14v-3h2a1 1 0 0 0 1-1V3a1 1 0 0 0-1-1Zm0 1h4v1H2Zm6 0 2 1.25L12 3v2.5l2 1-2 1V10l-2-1.25L8 10V7.5l-2-1 2-1zM2 5h3v1H2Zm0 2h3v1H2Zm0 2h4v1H2Z" /></symbol>
  <symbol id="file-icon-changelog" viewBox="0 0 24 24" stroke="none" fill="none" data-filenames="changelog changelog.md changelog.rst changelog.txt changes changes.md changes.rst changes.txt"><path d="M0 0h24v24H0z" /><path fill="#8bc34a" d="M13 3a9 9 0 0 0-9 9H1l4 4 4-4H6c0-3.87 3.13-7 7-7s7 3.13 7 7-3.13 7-7 7c-1.93 0-3.68-.79-4.94-2.06l-1.42 1.42A8.95 8.95 0 0 0 13 21a9 9 0 0 0 0-18m-1 5v5l4.25 2.52.77-1.28-3.52-2.09V8z" /></symbol>
  <symbol id="file-icon-clojure" viewBox="0 0 256 256" stroke="none" fill="#000" data-extensions="clj cljc cljs cljx clojure edn"><path fill="#64dd17" d="M123.456 129.975a507 507 0 0 0-3.54 7.846c-4.406 9.981-9.284 22.127-11.066 29.908-.64 2.77-1.037 6.205-1.03 10.013 0 1.506.081 3.09.21 4.702a58.1 58.1 0 0 0 19.98 3.559 58.2 58.2 0 0 0 18.29-2.98c-1.352-1.237-2.642-2.554-3.816-4.038-7.796-9.942-12.146-24.512-19.028-49.01m-28.784-49.39C79.782 91.08 70.039 108.387 70.002 128c.037 19.32 9.487 36.403 24.002 46.94 3.56-14.83 12.485-28.41 25.868-55.63a219 219 0 0 0-2.714-7.083c-3.708-9.3-9.059-20.102-13.834-24.993-2.435-2.555-5.389-4.763-8.652-6.648" /><path fill="#7cb342" d="M178.532 194.535c-7.683-.963-14.023-2.124-19.57-4.081a69.4 69.4 0 0 1-30.958 7.249c-38.491 0-69.693-31.198-69.698-69.7 0-20.891 9.203-39.62 23.764-52.392-3.895-.94-7.956-1.49-12.104-1.482-20.45.193-42.037 11.51-51.025 42.075-.84 4.45-.64 7.813-.64 11.8 0 60.591 49.12 109.715 109.705 109.715 37.104 0 69.882-18.437 89.732-46.633-10.736 2.675-21.06 3.955-29.902 3.982-3.314 0-6.425-.177-9.305-.53" /><path fill="#29b6f6" d="M157.922 173.271c.678.336 2.213.884 4.35 1.49 14.375-10.553 23.717-27.552 23.754-46.764h-.005c-.055-32.03-25.974-57.945-58.011-58.009a58.2 58.2 0 0 0-18.213 2.961c11.779 13.426 17.443 32.613 22.922 53.6l.01.025c.01.017 1.752 5.828 4.743 13.538 2.97 7.7 7.203 17.231 11.818 24.178 3.03 4.655 6.363 8 8.632 8.981" /><path fill="#1e88e5" d="M128.009 18.29c-36.746 0-69.25 18.089-89.16 45.826 10.361-6.49 20.941-8.83 30.174-8.747 12.753.037 22.779 3.991 27.589 6.696a51 51 0 0 1 3.345 2.131 69.4 69.4 0 0 1 28.049-5.894c38.496.004 69.703 31.202 69.709 69.698h-.006c0 19.409-7.938 36.957-20.736 49.594 3.142.352 6.492.571 9.912.554 12.15.006 25.284-2.675 35.13-10.956 6.42-5.408 11.798-13.327 14.78-25.199.584-4.586.92-9.247.92-13.991 0-60.588-49.116-109.715-109.705-109.715" /></symbol>
  <symbol id="file-icon-cmake" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="cmake" data-filenames="cmakecache.txt cmakelists.txt cmakepresets.json"><path fill="#1e88e5" d="M11.94 2.984 2.928 21.017l9.875-8.47z" /><path fill="#e53935" d="m11.958 2.982.002.29 1.312 14.499-.002.006.023.26 7.363 2.978h.415l-.158-.31-.114-.228h-.001l-8.84-17.494z" /><path fill="#7cb342" d="m8.558 16.13-5.627 4.884h17.743v-.016z" /></symbol>
  <symbol id="file-icon-console" viewBox="0 0 16 16" stroke="none" fill="#000" data-extensions="awk bash bash_aliases bash_login bash_logout bash_profile bashrc bat cmd csh cshrc ebuild eclass exp fish ksh nu profile sh tcsh tcshrc xprofile xsession xsessionrc xsh yash_profile yashrc zlogin zlogout zprofile zsh zsh-theme zshenv zshrc" data-filenames=".envrc .hushlogin apkbuild bashrc_apple_terminal commit-msg pkgbuild post-merge pre-commit pre-push zlogin zlogout zprofile zshenv zshrc zshrc_apple_terminal"><path fill="#ff7043" d="M2 2a1 1 0 0 0-1 1v10c0 .554.446 1 1 1h12c.554 0 1-.446 1-1V3a1 1 0 0 0-1-1zm0 3h12v8H2zm1 2 2 2-2 2 1 1 3-3-3-3zm5 3.5V12h5v-1.5z" /></symbol>
  <symbol id="file-icon-cpp" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="c++ c++m cc ccm cp cpp cppm cxx cxxm h.in hpp.in ii ipp ixx mii tpp txx"><path fill="#0288d1" d="M28 14v-4h-2v4h-6v-4h-2v4h-4v2h4v4h2v-4h6v4h2v-4h4v-2z" /><path fill="#0288d1" d="M13.563 22A5.57 5.57 0 0 1 8 16.437v-2.873A5.57 5.57 0 0 1 13.563 8H18V2h-4.437A11.563 11.563 0 0 0 2 13.563v2.873A11.564 11.564 0 0 0 13.563 28H18v-6Z" /></symbol>
  <symbol id="file-icon-crystal" viewBox="0 0 200 200" stroke="none" fill="#000" data-extensions="cr ecr"><path fill="#37474f" d="m179.363 121.67-57.623 57.507c-.23.23-.576.346-.806.23l-78.713-21.09c-.346-.115-.577-.345-.577-.576L20.44 79.144c-.115-.345 0-.576.23-.806L78.294 20.83c.23-.23.576-.346.807-.23l78.713 21.09c.345.114.576.345.576.575l21.09 78.597c.23.346.115.577-.115.807zm-77.215-62.58-77.33 20.63c-.115 0-.23.23-.115.345l56.586 56.47c.115.115.346.115.346-.115l20.744-77.215c.115 0-.115-.23-.23-.116z" /></symbol>
  <symbol id="file-icon-csharp" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="cs csharp csx"><path fill="#0288d1" d="M30 14v-2h-2V8h-2v4h-2V8h-2v4h-2v2h2v2h-2v2h2v4h2v-4h2v4h2v-4h2v-2h-2v-2Zm-4 2h-2v-2h2Zm-12.437 6A5.57 5.57 0 0 1 8 16.437v-2.873A5.57 5.57 0 0 1 13.563 8H18V2h-4.437A11.563 11.563 0 0 0 2 13.563v2.873A11.564 11.564 0 0 0 13.563 28H18v-6Z" /></symbol>
  <symbol id="file-icon-css" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="css"><path fill="#7e57c2" d="M20 18h-2v-2h-2v2c0 .193 0 .703 1.254 1.033A3.345 3.345 0 0 1 20 22h2v2h2v-2c0-.388-.562-.851-1.254-1.034C20.356 20.34 20 18.84 20 18m-3.254 2.966C14.356 20.34 14 18.84 14 18h-2v-2h-2v8h2v-2h4v2h2v-2c0-.388-.562-.851-1.254-1.034" /><path fill="#7e57c2" d="M24 4H4v20a4 4 0 0 0 4 4h16.16A3.84 3.84 0 0 0 28 24.16V8a4 4 0 0 0-4-4m2 14h-2v-2h-2v2c0 .193 0 .703 1.254 1.033A3.345 3.345 0 0 1 26 22v2a2 2 0 0 1-2 2h-2a2 2 0 0 1-2-2 2 2 0 0 1-2 2h-2a2 2 0 0 1-2-2 2 2 0 0 1-2 2h-2a2 2 0 0 1-2-2v-8a2 2 0 0 1 2-2h2a2 2 0 0 1 2 2 2 2 0 0 1 2-2h2a2 2 0 0 1 2 2 2 2 0 0 1 2-2h2a2 2 0 0 1 2 2Z" /></symbol>
  <symbol id="file-icon-css-map" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="css.map"><path fill="#7e57c2" d="M26 11.998v2h2v14H14v-2h-2v4L30 30V11.998Z" /><path fill="#7e57c2" d="M16 14h-2v-2h-2v2c0 .193 0 .703 1.254 1.033A3.345 3.345 0 0 1 16 18h2v2h2v-2c0-.388-.562-.851-1.254-1.034C16.356 16.34 16 14.84 16 14m-3.254 2.966C10.356 16.34 10 14.84 10 14H8v-2H6v8h2v-2h4v2h2v-2c0-.388-.562-.851-1.254-1.034" /><path fill="#7e57c2" d="M2 2v21.998h22V2Zm20 12h-2v-2h-2v2c0 .193 0 .703 1.254 1.033A3.345 3.345 0 0 1 22 18v2a2 2 0 0 1-2 2h-2a2 2 0 0 1-2-2 2 2 0 0 1-2 2h-2a2 2 0 0 1-2-2 2 2 0 0 1-2 2H6a2 2 0 0 1-2-2v-8a2 2 0 0 1 2-2h2a2 2 0 0 1 2 2 2 2 0 0 1 2-2h2a2 2 0 0 1 2 2 2 2 0 0 1 2-2h2a2 2 0 0 1 2 2Z" /></symbol>
  <symbol id="file-icon-cuda" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="cu cuh"><path fill="#7cb342" d="M12.496 10.16c-.184 0-.314.01-.496.022V12a7 7 0 0 1 .991-.062 7.34 7.34 0 0 1 5.335 2.457l-2.72 2.156c-1.213-1.922-1.568-2.767-3.606-3v5.468a4.8 4.8 0 0 0 1.486.234c3.969 0 7.667-4.847 7.667-4.847s-3.427-4.402-8.657-4.246m-9.222 4.468A12.46 12.46 0 0 1 12 10.184V8.715c-6.407.489-12 5.602-12 5.602s3.202 8.56 12 9.337v-1.641c-6.454-.756-8.726-7.385-8.726-7.385" /><path fill="#7cb342" d="M12 13.54V12a11.17 11.17 0 0 0-6.3 2.828s1.424 4.791 6.3 5.614v-1.423a6.48 6.48 0 0 1-3.72-3.913A5.04 5.04 0 0 1 12 13.54m0-7.566v2.74l.496-.032c7.267-.234 12.014 5.624 12.014 5.624s-5.442 6.247-11.107 6.247A8.4 8.4 0 0 1 12 20.431V22a11 11 0 0 0 1.19.108c5.276 0 9.058-2.478 12.757-5.479.612.467 3.12 1.59 3.64 2.079-3.51 2.779-11.696 5.013-16.337 5.013a12 12 0 0 1-1.25-.066V26h20V6Z" /></symbol>
  <symbol id="file-icon-dart" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="dart" data-filenames=".pubignore"><path fill="#4fc3f7" d="M16.83 2a1.3 1.3 0 0 0-.916.377l-.013.01L7.323 7.34l8.556 8.55v.005l10.283 10.277 1.96-3.529-7.068-16.96-3.299-3.297A1.3 1.3 0 0 0 16.828 2Z" /><path fill="#01579b" d="m7.343 7.32-4.955 8.565-.01.013a1.297 1.297 0 0 0 .004 1.835l.005.005 4.106 4.107 16.064 6.314 3.632-2.015-.098-.098-.025.002L15.995 15.97h-.012z" /><path fill="#01579b" d="m7.321 7.324 8.753 8.755h.013L26.16 26.156l3.835-.73L30 14.089l-4.049-3.965a6.5 6.5 0 0 0-3.618-1.612l.002-.043L7.323 7.325Z" /><path fill="#64b5f6" d="m7.332 7.335 8.758 8.75v.013l10.079 10.071L25.436 30H14.09l-3.967-4.048a6.5 6.5 0 0 1-1.611-3.618l-.045.004Z" /></symbol>
  <symbol id="file-icon-database" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="accdb accde adp bak bdb db db3 dbf dblite dblite3 debugsymbols dsql fdb feather frm gdb ibd kdbx ldf mdb mde mdf myd myi ndf odb orc parquet pdb pgsql pkb pks plpgsql postgres psql sdf sql sqlite sqlite3 sqlnb"><path fill="#ffca28" d="M16 24c-5.525 0-10-.9-10-2v4c0 1.1 4.475 2 10 2s10-.9 10-2v-4c0 1.1-4.475 2-10 2m0-8c-5.525 0-10-.9-10-2v4c0 1.1 4.475 2 10 2s10-.9 10-2v-4c0 1.1-4.475 2-10 2m0-12C10.477 4 6 4.895 6 6v4c0 1.1 4.475 2 10 2s10-.9 10-2V6c0-1.105-4.477-2-10-2" /></symbol>
  <symbol id="file-icon-deno" viewBox="0 0 32 32" stroke="none" fill="#000" data-filenames="deno.json deno.jsonc deno.lock"><path fill="#455a64" d="M3.288 23.102A13.937 14.098 0 0 1 2 17.16c0-.553.028-1.09.091-1.622a14.049 14.211 0 0 1 .273-1.586 14 14.162 0 0 1 4.333-7.37 14.007 14.169 0 0 1 6.37-3.272 14.028 14.19 0 0 1 3.997-.27 13.958 14.12 0 0 1 4.76 1.24 14.021 14.183 0 0 1 3.241 2.089 14.028 14.19 0 0 1 4.732 8.355A14.063 14.225 0 0 1 30 17.161a14.175 14.339 0 0 1-.042 1.076 13.986 14.147 0 0 1-.847 3.902 14.007 14.169 0 0 1-2.779 4.574A7.245 7.329 0 0 1 21.166 29a5.054 5.112 0 0 1-4.816-6.444c.119-.453.434-1.317.889-1.699a5.334 5.396 0 0 1-1.435-.977c-.049-.057-.042-.156.007-.22a.182.184 0 0 1 .203-.056 10.206 10.324 0 0 0 1.596.41c.777.128 1.736.298 2.709.34 2.366.12 4.844-.956 5.614-3.094.763-2.146.469-4.263-2.289-5.53-2.758-1.275-4.032-2.783-6.258-3.696-1.456-.595-3.073-.241-4.732.694-4.48 2.5-8.491 10.408-6.643 17.737a.224.227 0 0 1-.364.22 14.077 14.24 0 0 1-1.463-1.927 14.021 14.183 0 0 1-.896-1.656M15.503 9.018c.749-.057 1.414.595 1.526 1.459.147 1.154-.273 2.35-1.645 2.379-1.183.02-1.54-1.176-1.456-1.905.077-.73.665-1.862 1.568-1.933z" /></symbol>
  <symbol id="file-icon-diff" viewBox="0 0 24 24" stroke="none" fill="none" data-extensions="diff rej"><path d="M0 0h24v24H0z" /><path fill="#42a5f5" d="M18 23H4c-1.1 0-2-.9-2-2V7h2v14h14zM14.5 7V5h-2v2h-2v2h2v2h2V9h2V7zm2 6h-6v2h6zM15 1H8c-1.1 0-1.99.9-1.99 2L6 17c0 1.1.89 2 1.99 2H19c1.1 0 2-.9 2-2V7zm4 16H8V3h6.17L19 7.83z" /></symbol>
  <symbol id="file-icon-dll" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="dll ilk so"><path fill="#42a5f5" d="M6 2a2 2 0 0 0-2 2v16c0 1.11.89 2 2 2h6v-2H6V4h7v5h5v3h2V8l-6-6m4 12a.26.26 0 0 0-.26.21l-.19 1.32c-.3.13-.59.29-.85.47l-1.24-.5c-.11 0-.24 0-.31.13l-1 1.73c-.06.11-.04.24.06.32l1.06.82a4.2 4.2 0 0 0 0 1l-1.06.82a.26.26 0 0 0-.06.32l1 1.73c.06.13.19.13.31.13l1.24-.5c.26.18.54.35.85.47l.19 1.32c.02.12.12.21.26.21h2c.11 0 .22-.09.24-.21l.19-1.32c.3-.13.57-.29.84-.47l1.23.5c.13 0 .26 0 .33-.13l1-1.73a.26.26 0 0 0-.06-.32l-1.07-.82c.02-.17.04-.33.04-.5s-.01-.33-.04-.5l1.06-.82a.26.26 0 0 0 .06-.32l-1-1.73c-.06-.13-.19-.13-.32-.13l-1.23.5c-.27-.18-.54-.35-.85-.47l-.19-1.32A.236.236 0 0 0 20 14m-1 3.5c.83 0 1.5.67 1.5 1.5s-.67 1.5-1.5 1.5c-.84 0-1.5-.67-1.5-1.5s.67-1.5 1.5-1.5" /></symbol>
  <symbol id="file-icon-docker" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="compose.yaml compose.yml containerfile containerignore docker-compose.yaml docker-compose.yml dockerfile dockerignore" data-filenames="compose.alpha.yaml compose.alpha.yml compose.beta.yaml compose.beta.yml compose.ci.yaml compose.ci.yml compose.dev.yaml compose.dev.yml compose.development.yaml compose.development.yml compose.local.yaml compose.local.yml compose.override.yaml compose.override.yml compose.prod.yaml compose.prod.yml compose.production.yaml compose.production.yml compose.stage.yaml compose.stage.yml compose.staging.yaml compose.staging.yml compose.test.yaml compose.test.yml compose.testing.yaml compose.testing.yml compose.web.yaml compose.web.yml compose.worker.yaml compose.worker.yml compose.yaml compose.yml containerfile containerfile.alpha containerfile.beta containerfile.ci containerfile.dev containerfile.development containerfile.local containerfile.prod containerfile.production containerfile.stage containerfile.staging containerfile.test containerfile.testing containerfile.web containerfile.worker docker-compose.alpha.yaml docker-compose.alpha.yml docker-compose.beta.yaml docker-compose.beta.yml docker-compose.ci.yaml docker-compose.ci.yml docker-compose.dev.yaml docker-compose.dev.yml docker-compose.development.yaml docker-compose.development.yml docker-compose.local.yaml docker-compose.local.yml docker-compose.override.yaml docker-compose.override.yml docker-compose.prod.yaml docker-compose.prod.yml docker-compose.production.yaml docker-compose.production.yml docker-compose.stage.yaml docker-compose.stage.yml docker-compose.staging.yaml docker-compose.staging.yml docker-compose.test.yaml docker-compose.test.yml docker-compose.testing.yaml docker-compose.testing.yml docker-compose.web.yaml docker-compose.web.yml docker-compose.worker.yaml docker-compose.worker.yml docker-compose.yaml docker-compose.yml dockerfile dockerfile.alpha dockerfile.beta dockerfile.ci dockerfile.dev dockerfile.development dockerfile.local dockerfile.prod dockerfile.production dockerfile.stage dockerfile.staging dockerfile.test dockerfile.testing dockerfile.web dockerfile.windows dockerfile.worker"><path fill="#0288d1" d="M21.81 10.25c-.06-.04-.56-.43-1.64-.43-.28 0-.56.03-.84.08-.21-1.4-1.38-2.11-1.43-2.14l-.29-.17-.18.27c-.24.36-.43.77-.51 1.19-.2.8-.08 1.56.33 2.21-.49.28-1.29.35-1.46.35H2.62c-.34 0-.62.28-.62.63 0 1.15.18 2.3.58 3.38.45 1.19 1.13 2.07 2 2.61.98.6 2.59.94 4.42.94.79 0 1.61-.07 2.42-.22 1.12-.2 2.2-.59 3.19-1.16A8.3 8.3 0 0 0 16.78 16c1.05-1.17 1.67-2.5 2.12-3.65h.19c1.14 0 1.85-.46 2.24-.85.26-.24.45-.53.59-.87l.08-.24zm-17.96.99h1.76c.08 0 .16-.07.16-.16V9.5c0-.08-.07-.16-.16-.16H3.85c-.09 0-.16.07-.16.16v1.58c.01.09.07.16.16.16m2.43 0h1.76c.08 0 .16-.07.16-.16V9.5c0-.08-.07-.16-.16-.16H6.28c-.09 0-.16.07-.16.16v1.58c.01.09.07.16.16.16m2.47 0h1.75c.1 0 .17-.07.17-.16V9.5c0-.08-.06-.16-.17-.16H8.75c-.08 0-.15.07-.15.16v1.58c0 .09.06.16.15.16m2.44 0h1.77c.08 0 .15-.07.15-.16V9.5c0-.08-.06-.16-.15-.16h-1.77c-.08 0-.15.07-.15.16v1.58c0 .09.07.16.15.16M6.28 9h1.76c.08 0 .16-.09.16-.18V7.25c0-.09-.07-.16-.16-.16H6.28c-.09 0-.16.06-.16.16v1.57c.01.09.07.18.16.18m2.47 0h1.75c.1 0 .17-.09.17-.18V7.25c0-.09-.06-.16-.17-.16H8.75c-.08 0-.15.06-.15.16v1.57c0 .09.06.18.15.18m2.44 0h1.77c.08 0 .15-.09.15-.18V7.25c0-.09-.07-.16-.15-.16h-1.77c-.08 0-.15.06-.15.16v1.57c0 .09.07.18.15.18m0-2.28h1.77c.08 0 .15-.07.15-.16V5c0-.1-.07-.17-.15-.17h-1.77c-.08 0-.15.06-.15.17v1.56c0 .08.07.16.15.16m2.46 4.52h1.76c.09 0 .16-.07.16-.16V9.5c0-.08-.07-.16-.16-.16h-1.76c-.08 0-.15.07-.15.16v1.58c0 .09.07.16.15.16" /></symbol>
  <symbol id="file-icon-document" viewBox="0 0 24 24" stroke="none" fill="none" data-extensions="txt"><path d="M0 0h24v24H0z" /><path fill="#42a5f5" d="M8 16h8v2H8zm0-4h8v2H8zm6-10H6c-1.1 0-2 .9-2 2v16c0 1.1.89 2 1.99 2H18c1.1 0 2-.9 2-2V8zm4 18H6V4h7v5h5z" /></symbol>
  <symbol id="file-icon-drawio" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="dio drawio"><path fill="#fb8c00" d="m25.329 20-7.001-8H20V4h-8v8h1.672l-7.001 8H4v8h8v-8H9.328L16 12.376 22.672 20H20v8h8v-8z" /></symbol>
  <symbol id="file-icon-editorconfig" viewBox="0 0 3473 3473" stroke="none" fill="#000" data-filenames=".ecrc .editorconfig .editorconfig-checker.json"><path fill="#ede7f6" d="M989.342 1977.409c41.146-26.835 75.137-93.922 54.564-141.33-56.353 24.151-53.67 79.61-54.564 141.33m636.877 153.851c44.724-14.311 87.66-64.402 63.509-116.283-34.886 24.151-57.248 57.247-63.51 116.284z" /><g fill="#fafafa"><path d="M374.827 2871.899c0 56.352 14.312 117.178 53.67 138.645 144.907 81.4 652.977 17.89 825.614-20.573 90.343-20.573 163.692-87.66 248.668-124.334 191.421-83.187 330.067-150.274 483.025-262.085 110.916-81.399 287.131-310.388 305.915-447.245l-151.169-33.991c-3.578 153.852-38.463 188.737-175.32 224.517-92.132 25.046-271.925 30.413-365.846 14.312-124.334-20.574-180.687-85.871-237.04-160.114-109.128-144.907 24.151-245.985-148.485-255.824-181.582 222.728-501.81 62.614-642.244 40.252-59.93 86.765-200.366 650.294-198.577 779.1 86.766-29.517 141.33 2.684 219.15 33.097 275.503 106.444 34.885 200.366-75.137 172.636-75.137-17.89-98.394-67.086-142.224-98.393m360.48-1285.383c111.81 21.468 211.1 67.982 305.915 115.39 154.747 76.926 182.476 66.192 196.788 173.53 1.789 19.68-1.789 30.413 54.564 48.303 94.816 29.518-54.564-23.257 199.471-22.362 151.169.894 497.337 61.72 609.148 132.384 46.513 29.519 37.568 67.087 194.999 62.615-1.79-185.16-50.986-461.557-123.44-631.51-88.554-205.733-205.733-237.04-444.561-313.966-139.54-44.725-549.217-93.922-676.235-15.207-118.967 74.243-141.33 162.798-252.246 318.439-32.202 45.619-43.83 80.504-64.403 132.384" /><path d="M1720.14 1966.675c89.45 36.674-4.472 273.714-128.806 216.466-40.252-113.6 55.458-178.003 81.398-228.99-53.67-8.05-206.627-32.2-252.246-15.206-59.036 22.363-72.454 148.486-42.041 207.522 143.118 280.87 775.523 220.94 708.436 2.684-26.835-88.555-51.88-102.867-142.224-133.28-72.454-24.15-144.907-49.196-224.517-49.196m-1124.374-31.307c71.56 68.875 233.462 79.61 338.117 84.976 13.418-138.646 25.046-242.407 135.963-234.356 54.564 74.242 25.94 161.902-31.307 218.255 97.5-.894 153.852-74.242 139.54-180.687-82.293-59.036-331.856-177.109-457.084-194.104-34.885 37.569-120.756 243.301-125.229 305.916" /></g><path d="M427.602 2820.913c59.036-5.367 212.889 39.357 225.412 89.449-95.71 11.628-217.361 2.683-225.412-89.45zm-52.775 50.986c43.83 31.307 67.087 80.504 142.224 98.393 110.022 27.73 350.64-66.192 75.137-172.636-77.82-30.413-132.384-62.614-219.15-33.096-1.789-128.807 138.646-692.336 198.577-779.101 140.435 22.362 460.662 182.476 642.244-40.252 172.636 9.84 39.357 110.917 148.485 255.824 56.353 74.243 112.706 139.54 237.04 160.114 93.921 16.1 273.714 10.734 365.846-14.312 136.857-35.78 171.742-70.665 175.32-224.517l151.17 33.99c-18.785 136.858-195 365.847-305.916 447.246-152.958 111.81-291.604 178.898-483.025 262.085-84.976 36.674-158.325 103.761-248.668 124.334-172.637 38.463-680.707 101.972-825.614 20.574-39.358-21.468-53.67-82.294-53.67-138.646M1626.22 2131.26c6.261-59.037 28.623-92.133 63.508-116.284 24.152 51.88-18.784 101.972-63.508 116.284m93.921-164.586c79.61 0 152.063 25.045 224.517 49.197 90.344 30.412 115.39 44.724 142.224 133.279 67.087 218.255-565.318 278.186-708.436-2.684-30.413-59.036-16.995-185.16 42.041-207.522 45.619-16.995 198.577 7.156 252.246 15.207-25.94 50.986-121.65 115.389-81.398 228.99 124.334 57.247 218.255-179.793 128.806-216.467m-730.798 10.734c.894-61.72-1.79-117.179 54.564-141.33 20.573 47.408-13.418 114.495-54.564 141.33m-393.576-42.041c4.473-62.615 90.344-268.347 125.229-305.916 125.228 16.995 374.791 135.068 457.084 194.104 14.312 106.445-42.04 179.793-139.54 180.687 57.247-56.353 85.87-144.013 31.307-218.255-110.917-8.05-122.545 95.71-135.963 234.356-104.655-5.367-266.558-16.1-338.117-84.976m-89.449-71.56c-33.096-91.238-33.096-233.462 107.339-245.09l-71.56 199.471c-18.783 42.936-18.783 33.096-35.779 45.62zm228.99-277.292c20.573-51.88 32.201-86.765 64.403-132.384 110.917-155.641 133.279-244.196 252.246-318.439 127.018-78.715 536.694-29.518 676.235 15.207 238.828 76.926 356.007 108.233 444.561 313.966 72.454 169.953 121.65 446.35 123.44 631.51-157.43 4.472-148.486-33.096-195-62.615-111.81-70.664-457.978-131.49-609.147-132.384-254.035-.895-104.655 51.88-199.471 22.362-56.353-17.89-52.775-28.624-54.564-48.302-14.312-107.34-42.041-96.605-196.788-173.531-94.816-47.408-194.104-93.922-305.915-115.39m1583.247-43.83c-16.995-56.352 14.312-52.775 68.876-91.238 31.307-22.362 56.353-45.619 94.816-67.086 144.013-80.504 412.36-93.922 526.854 1.789 46.514 38.463 122.545 113.6 110.917 211.994-24.151 195.893-158.325 303.232-268.347 392.68-111.811 91.239-297.865 185.16-490.18 122.546-16.101-39.358-3.578-288.92-22.363-381.053-16.995-82.293-8.05-91.238 39.358-140.435 139.54-144.907 441.878-250.457 613.62-126.123 72.454 53.67 51.88 74.243 89.449 115.39 46.513-50.092-40.252-218.256-360.48-207.522-217.36 7.156-311.282 177.109-402.52 169.058m-1302.377-508.964c4.472-124.335 118.967-381.948 233.461-471.397 138.646-107.338 283.554-208.416 496.442-87.66 52.775 29.519 50.092 44.725 55.459 118.073 4.472 70.665-1.79 96.605-19.679 153.852-141.33 456.19-259.402 194.105-712.014 302.338 16.995-148.485 145.802-280.87 217.361-349.746 122.545-118.967 211.1-195.893 395.365-170.847 50.986 84.976 56.352 138.646-5.367 237.934-82.293 132.385-102.867 124.334-90.344 214.678 64.403-16.101 84.082-78.715 113.6-141.33 179.793-375.686-81.398-421.305-241.512-352.429-107.339 45.62-298.76 256.719-361.374 383.736-12.523 25.046-25.94 57.248-37.568 84.977zm708.436 18.784c18.784-111.811 129.7-139.54 129.7-483.92 0-148.485-182.475-281.764-421.304-182.475-204.838 84.082-236.145 148.485-345.273 313.071-102.867 155.642-99.289 326.49-187.843 470.502-25.94 41.147-49.197 55.458-77.82 96.605-20.574 30.413-35.78 68.876-56.354 104.655-42.04 68.876-84.976 118.968-118.967 201.26-107.339 2.684-197.682 4.473-208.416 115.39-14.312 152.063 57.247 189.632 57.247 246.879-.894 61.72-251.351 684.285-181.581 1055.498 19.679 101.972 86.765 102.867 194.104 115.39 258.508 31.307 593.942 20.573 825.614-72.454l420.41-201.26c106.445-59.931 285.343-173.532 364.953-256.72 56.353-58.141 85.87-107.338 134.173-176.214 66.192-96.605 67.981-94.816 82.293-226.306 87.66 16.101 251.352 54.564 305.916 101.972-6.262 61.72-36.674 32.202-36.674 87.66 34.885.895 93.027-42.935 107.339-91.238-36.675-53.67-75.138-44.724-127.913-87.66 42.042-33.096 118.073-48.302 176.215-72.453 125.229-51.88 339.012-209.311 391.787-352.43 42.04-115.389 10.734-307.704-57.248-382.841-71.559-78.715-237.934-118.967-373.897-118.967-161.902 0-329.172 116.283-459.767 166.375-50.092-43.83-53.67-93.922-90.344-142.224-42.04-57.248-315.755-200.366-446.35-228.095" /><path fill="#efebe9" d="M2318.554 1542.686c91.238 8.05 185.16-161.902 402.52-169.058 320.228-10.734 406.993 157.43 360.48 207.521-37.569-41.146-16.995-61.72-89.45-115.389-171.741-124.334-474.079-18.784-613.62 126.123-47.407 49.197-56.352 58.142-39.357 140.435 18.785 92.133 6.262 341.695 22.362 381.053 192.316 62.614 378.37-31.307 490.181-122.545 110.022-89.45 244.196-196.788 268.347-392.681 11.628-98.394-64.403-173.531-110.917-211.994-114.494-95.71-382.841-82.293-526.854-1.79-38.463 21.468-63.51 44.725-94.816 67.087-54.564 38.464-85.871 34.886-68.876 91.238m-1302.377-508.964 43.83-77.821c11.628-27.73 25.045-59.93 37.568-84.977 62.614-127.017 254.035-338.117 361.374-383.736 160.114-68.876 421.305-23.257 241.512 352.43-29.518 62.614-49.197 125.228-113.6 141.329-12.523-90.344 8.05-82.293 90.344-214.678 61.72-99.288 56.353-152.958 5.367-237.934-184.265-25.046-272.82 51.88-395.365 170.847-71.56 68.876-200.366 201.26-217.361 349.746 452.612-108.233 570.685 153.852 712.014-302.338 17.89-57.247 24.151-83.187 19.679-153.852-5.367-73.348-2.684-88.554-55.459-118.073-212.888-120.756-357.796-19.678-496.442 87.66-114.494 89.45-228.989 347.062-233.461 471.397" /><path fill="#eee" d="M506.317 1863.808c16.996-12.523 16.996-2.683 35.78-45.619l71.559-199.47c-140.435 11.627-140.435 153.851-107.339 245.09z" /><path fill="#efebe9" d="M653.014 2910.362c-12.523-50.092-166.376-94.816-225.412-89.45 8.05 92.133 129.701 101.078 225.412 89.45" /></symbol>
  <symbol id="file-icon-ejs" viewBox="0 0 24 24" stroke="none" fill="none" data-extensions="ejs"><path fill="#ffca28" d="M8.046 4.862.908 12l7.138 7.138 2.71-2.691L6.308 12l4.446-4.447z" /><ellipse cx="14.543" cy="7.812" stroke="#ffca28" stroke-width="1.455" rx="2.101" ry="2.798" /><path fill="#ffca28" d="m20.616 4.152 1.47.69-7.783 15.005-1.47-.69z" /><ellipse cx="20.35" cy="16.198" stroke="#ffca28" stroke-width="1.455" rx="2.101" ry="2.798" /></symbol>
  <symbol id="file-icon-elixir" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="eex ex exs heex leex"><path fill="#9575cd" d="M12.173 22.681c-3.86 0-6.99-3.64-6.99-8.13 0-3.678 2.773-8.172 4.916-10.91 1.014-1.296 2.93-2.322 2.93-2.322s-.982 5.239 1.683 7.319c2.366 1.847 4.106 4.25 4.106 6.363 0 4.232-2.784 7.68-6.645 7.68" /></symbol>
  <symbol id="file-icon-elm" viewBox="0 0 323 323" stroke="none" fill="#000" data-extensions="elm"><path fill="#ffb300" d="m106.716 99.763 54.785 54.782 54.779-54.782z" /><path fill="#64dd17" d="M96.881 89.93H216.83l-55.18-55.184H41.7zm131.546 11.593 59.705 59.704L228.16 221.2l-59.705-59.704z" /><path fill="#00b8d4" d="m175.552 34.746 112.703 112.695V34.746z" /><path fill="#455a64" d="m34.746 281.3 119.8-119.8-119.8-119.8z" /><path fill="#ffb300" d="m288.255 175.01-53.148 53.149 53.148 53.14z" /><path fill="#00b8d4" d="M281.3 288.254 161.5 168.455l-119.8 119.8z" /></symbol>
  <symbol id="file-icon-epub" viewBox="0 0 16 16" stroke="none" fill="#000" data-extensions="epub"><path fill="#8bc34a" d="M8 12.401 3.601 8 8 3.601l1.468 1.466L6.534 8 8 9.467l4.4-4.4-3.833-3.832a.8.8 0 0 0-1.133 0L1.235 7.434a.8.8 0 0 0 0 1.133l6.199 6.199a.8.8 0 0 0 1.133 0l6.199-6.199a.803.803 0 0 0 0-1.133l-.9-.899z" /></symbol>
  <symbol id="file-icon-erlang" viewBox="0 0 30 30" stroke="none" fill="#000" data-extensions="erl"><path fill="#f44336" d="M5.207 4.33q-.072.075-.143.153Q1.5 8.476 1.5 15.33c0 4.418 1.155 7.862 3.459 10.34h19.415c2.553-1.152 4.127-3.43 4.127-3.43l-3.147-2.52L23.9 21.1c-.867.773-.845.931-2.315 1.78-1.495.674-3.04.966-4.634.966-2.515 0-4.423-.909-5.723-2.059-1.286-1.15-1.985-4.511-2.096-6.68l17.458.067-.183-1.472s-.847-7.129-2.541-9.372zm8.76.846c1.565 0 3.22.535 3.961 1.471.74.937.931 1.667.973 3.524H9.11c.112-1.955.436-2.81 1.373-3.698.936-.887 2.03-1.297 3.484-1.297" /></symbol>
  <symbol id="file-icon-eslint" viewBox="0 0 32 32" stroke="none" fill="#000" data-filenames=".eslintcache .eslintignore .eslintrc .eslintrc-jsdoc.js .eslintrc-md.js .eslintrc.base.json .eslintrc.cjs .eslintrc.cts .eslintrc.js .eslintrc.json .eslintrc.json5 .eslintrc.jsonc .eslintrc.mjs .eslintrc.mts .eslintrc.toml .eslintrc.ts .eslintrc.yaml .eslintrc.yml eslint-options.js eslint.config.cjs eslint.config.cts eslint.config.js eslint.config.json eslint.config.json5 eslint.config.jsonc eslint.config.mjs eslint.config.mts eslint.config.toml eslint.config.ts eslint.config.yaml eslint.config.yml"><path fill="#3f51b5" d="M22.713 4H9.287a.5.5 0 0 0-.432.248l-6.708 11.5a.5.5 0 0 0 0 .504l6.708 11.5a.5.5 0 0 0 .432.248h13.426a.5.5 0 0 0 .432-.248l6.708-11.5a.5.5 0 0 0 0-.504l-6.708-11.5A.5.5 0 0 0 22.713 4m-6.937 20.888-7.5-3.75A.5.5 0 0 1 8 20.691v-9.382a.5.5 0 0 1 .276-.447l7.5-3.75a.5.5 0 0 1 .448 0l7.5 3.75a.5.5 0 0 1 .276.447v9.382a.5.5 0 0 1-.276.447l-7.5 3.75a.5.5 0 0 1-.448 0" /><path fill="#7986cb" d="M22 19.441v-6.882a.5.5 0 0 0-.276-.447l-5.5-2.75a.5.5 0 0 0-.448 0l-5.5 2.75a.5.5 0 0 0-.276.447v6.882a.5.5 0 0 0 .276.447l5.5 2.75a.5.5 0 0 0 .448 0l5.5-2.75a.5.5 0 0 0 .276-.447" /></symbol>
  <symbol id="file-icon-exe" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="exe msi"><path fill="#e64a19" d="M28 4H4a2 2 0 0 0-2 2v20a2 2 0 0 0 2 2h24a2 2 0 0 0 2-2V6a2 2 0 0 0-2-2m0 22H4V10h24Z" /></symbol>
  <symbol id="file-icon-figma" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="fig"><path fill="#f4511e" d="M12 4h4v8h-4a4 4 0 0 1-4-4 4 4 0 0 1 4-4" /><path fill="#ff8a65" d="M20 12h-4V4h4a4 4 0 0 1 4 4 4 4 0 0 1-4 4" /><rect width="8" height="8" x="16" y="12" fill="#29b6f6" rx="4" transform="rotate(180 20 16)" /><path fill="#7c4dff" d="M12 12h4v8h-4a4 4 0 0 1-4-4 4 4 0 0 1 4-4" /><path fill="#00e676" d="M12 20h4v4a4 4 0 0 1-4 4 4 4 0 0 1-4-4 4 4 0 0 1 4-4" /></symbol>
  <symbol id="file-icon-font" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="bmap eot fnt font fonts mrf ntf odttf otf sui suit ttc ttf woff woff2"><path fill="#f44336" d="M24 28h4L18 4h-4L4 28h4l8-19.422" /><path fill="#f44336" d="M8 20h16v4H8z" /></symbol>
  <symbol id="file-icon-fortran" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="f f03 f08 f77 f90 f95"><path fill="#ff7043" d="M6 4v2h3a1 1 0 0 1 1 1v18a1 1 0 0 1-1 1H6v2h12v-2h-3a1 1 0 0 1-1-1v-9h4a2 2 0 0 1 2 2v2h2V10h-2v2a2 2 0 0 1-2 2h-4V6h6a4 4 0 0 1 4 4h2V4Z" /></symbol>
  <symbol id="file-icon-fsharp" viewBox="0 0 500 500" stroke="none" fill="#000" data-extensions="fs fsi fsproj fsscript fsx"><path fill="#0288d1" d="m236.249 36.066-213.94 213.94 213.94 213.94v-84.36l-129.7-129.7 129.7-129.7z" /><path fill="#0288d1" d="m236.249 156.017-93.622 93.62 93.622 93.622z" /><path fill="#00b8d4" d="m263.759 36.047 213.94 213.94-213.94 213.94v-84.36l129.7-129.7-129.7-129.7z" /></symbol>
  <symbol id="file-icon-gemfile" viewBox="0 0 32 32" stroke="none" fill="#000" data-filenames="gemfile"><path fill="#e53935" d="M21.184 10.016V10H10.881l.016.033-.016-.017L8 14l8.032 10L24 14z" /><path fill="#e53935" d="m16 3.455 11 6.286v12.518l-11 6.286-11-6.286V9.741zM16 0 2 8v16l14 8 14-8V8z" /></symbol>
  <symbol id="file-icon-git" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="patch" data-filenames=".git .git-blame-ignore .git-blame-ignore-revs .git-for-windows-updater .gitattributes .gitattributes-global .gitattributes_global .gitconfig .gitignore .gitignore-global .gitignore_global .gitinclude .gitkeep .gitmessage .gitmodules .gitpreserve .keep commit_editmsg git-history git-rebase-todo merge_msg"><path fill="#e64a19" d="M13.172 2.828 11.78 4.22l1.91 1.91 2 2A2.986 2.986 0 0 1 20 10.81a3.25 3.25 0 0 1-.31 1.31l2.06 2a2.68 2.68 0 0 1 3.37.57 2.86 2.86 0 0 1 .88 2.117 3.02 3.02 0 0 1-.856 2.109A2.9 2.9 0 0 1 23 19.81a2.93 2.93 0 0 1-2.13-.87 2.694 2.694 0 0 1-.56-3.38l-2-2.06a3 3 0 0 1-.31.12V20a3 3 0 0 1 1.44 1.09 2.92 2.92 0 0 1 .56 1.72 2.88 2.88 0 0 1-.878 2.128 2.98 2.98 0 0 1-2.048.871 2.981 2.981 0 0 1-2.514-4.719A3 3 0 0 1 16 20v-6.38a2.96 2.96 0 0 1-1.44-1.09 2.9 2.9 0 0 1-.56-1.72 2.9 2.9 0 0 1 .31-1.31l-3.9-3.9-7.579 7.572a4 4 0 0 0-.001 5.658l10.342 10.342a4 4 0 0 0 5.656 0l10.344-10.344a4 4 0 0 0 0-5.656L18.828 2.828a4 4 0 0 0-5.656 0" /></symbol>
  <symbol id="file-icon-go" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="go"><path fill="#00acc1" d="M2 12h4v2H2zm-2 4h6v2H0zm4 4h2v2H4zm16.954-5H14v3h3.239a4.42 4.42 0 0 1-3.531 2 2.65 2.65 0 0 1-2.053-.858 2.86 2.86 0 0 1-.628-2.28A4.515 4.515 0 0 1 15.292 13a2.73 2.73 0 0 1 1.749.584l2.962-1.185A5.6 5.6 0 0 0 15.292 10a7.526 7.526 0 0 0-7.243 6.5 5.614 5.614 0 0 0 5.659 6.5 7.526 7.526 0 0 0 7.243-6.5 6.4 6.4 0 0 0 .003-1.5" /><path fill="#00acc1" d="M26.292 10a7.526 7.526 0 0 0-7.243 6.5 5.614 5.614 0 0 0 5.659 6.5 7.526 7.526 0 0 0 7.243-6.5 5.614 5.614 0 0 0-5.659-6.5m2.681 6.137A4.515 4.515 0 0 1 24.708 20a2.65 2.65 0 0 1-2.053-.858 2.86 2.86 0 0 1-.628-2.28A4.515 4.515 0 0 1 26.292 13a2.65 2.65 0 0 1 2.053.858 2.86 2.86 0 0 1 .628 2.28Z" /></symbol>
  <symbol id="file-icon-go-mod" viewBox="0 0 32 32" stroke="none" fill="#000" data-filenames="go.mod go.sum go.work go.work.sum"><path fill="#ec407a" d="M2 12h4v2H2zm-2 4h6v2H0zm4 4h2v2H4zm16.954-5H14v3h3.239a4.42 4.42 0 0 1-3.531 2 2.65 2.65 0 0 1-2.053-.858 2.86 2.86 0 0 1-.628-2.28A4.515 4.515 0 0 1 15.292 13a2.73 2.73 0 0 1 1.749.584l2.962-1.185A5.6 5.6 0 0 0 15.292 10a7.526 7.526 0 0 0-7.243 6.5 5.614 5.614 0 0 0 5.659 6.5 7.526 7.526 0 0 0 7.243-6.5 6.4 6.4 0 0 0 .003-1.5" /><path fill="#ec407a" d="M26.292 10a7.526 7.526 0 0 0-7.243 6.5 5.614 5.614 0 0 0 5.659 6.5 7.526 7.526 0 0 0 7.243-6.5 5.614 5.614 0 0 0-5.659-6.5m2.681 6.137A4.515 4.515 0 0 1 24.708 20a2.65 2.65 0 0 1-2.053-.858 2.86 2.86 0 0 1-.628-2.28A4.515 4.515 0 0 1 26.292 13a2.65 2.65 0 0 1 2.053.858 2.86 2.86 0 0 1 .628 2.28Z" /></symbol>
  <symbol id="file-icon-godot" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="gd"><path fill="#42a5f5" d="m26 22-1 4h-6l-1-4h-4l-1 4H7l-1-4-4-1v3a4 4 0 0 0 4 4h20a4 4 0 0 0 4-4v-3Z" /><path fill="#42a5f5" d="m31.75 10.745-2.5-4.33a.5.5 0 0 0-.683-.183l-2.793 1.612A10 10 0 0 0 24 6.838V2.5a.5.5 0 0 0-.5-.5h-5a.5.5 0 0 0-.5.5V6h-4V2.5a.5.5 0 0 0-.5-.5h-5a.5.5 0 0 0-.5.5v4.338a10 10 0 0 0-1.725.97l-2.73-1.576a.5.5 0 0 0-.683.183l-2.5 4.33a.5.5 0 0 0 .183.683L2.6 12.614A10 10 0 0 0 2 16v3l5 1 1 4h4l1-4h6l1 4h4l1-4 5-1v-3a10 10 0 0 0-.58-3.332l2.147-1.24a.5.5 0 0 0 .183-.683M9 18a3 3 0 1 1 3-3 3 3 0 0 1-3 3m9-2h-4v-2h4Zm5 2a3 3 0 1 1 3-3 3 3 0 0 1-3 3" /></symbol>
  <symbol id="file-icon-gradle" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="gradle" data-filenames="gradle-wrapper.properties gradle.properties gradlew gradlew.bat"><path fill="#0097a7" d="M16 10v2h6c-2 0-3-2-6-2" /><path fill="#0097a7" d="M26 4h-2a4 4 0 0 0-4 4h4a1 1 0 0 1 2 0v4H16v-2h-5.317A2.683 2.683 0 0 0 8 12.683v2.634A2.683 2.683 0 0 0 10.683 18H16v2h-5.98A4.02 4.02 0 0 1 6 16v-2c-2 0-4 4-4 8 0 5 1 6 2 6h4v-4h4v4h4v-4h4v4h4v-6a2 2 0 0 0 2-2v-2a4 4 0 0 0 4-4V8a4 4 0 0 0-4-4m-4 12h-2a2 2 0 0 1-2-2h6a2 2 0 0 1-2 2" /></symbol>
  <symbol id="file-icon-graphql" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="gql graphql" data-filenames=".graphqlconfig .graphqlrc .graphqlrc.cjs .graphqlrc.cts .graphqlrc.js .graphqlrc.json .graphqlrc.json5 .graphqlrc.jsonc .graphqlrc.mjs .graphqlrc.mts .graphqlrc.toml .graphqlrc.ts .graphqlrc.yaml .graphqlrc.yml graphql.config.cjs graphql.config.cts graphql.config.js graphql.config.json graphql.config.json5 graphql.config.jsonc graphql.config.mjs graphql.config.mts graphql.config.toml graphql.config.ts graphql.config.yaml graphql.config.yml"><path fill="#ec407a" d="M6 20h20v2H6z" /><circle cx="7" cy="21" r="3" fill="#ec407a" /><circle cx="16" cy="27" r="3" fill="#ec407a" /><circle cx="25" cy="21" r="3" fill="#ec407a" /><path fill="#ec407a" d="M6 10h20v2H6z" /><circle cx="7" cy="11" r="3" fill="#ec407a" /><circle cx="16" cy="5" r="3" fill="#ec407a" /><circle cx="25" cy="11" r="3" fill="#ec407a" /><path fill="#ec407a" d="M6 12h2v10H6zm18-2h2v12h-2z" /><path fill="#ec407a" d="m5.014 19.41 11.674 6.866L15.674 28 4 21.134z" /><path fill="#ec407a" d="M26.688 21.724 15.014 28.59 14 26.866 25.674 20zM5.124 10.382l11.415-7.29 1.077 1.686L6.2 12.068z" /><path fill="#ec407a" d="m25.798 12.067-11.415-7.29 1.077-1.685 11.415 7.29zM6.2 19.932l11.416 7.29-1.077 1.686-11.415-7.29z" /><path fill="#ec407a" d="m26.875 21.619-11.415 7.29-1.077-1.687 11.415-7.289zM5.877 22.6 16.04 3.686l1.762.946L7.638 23.546z" /><path fill="#ec407a" d="M24.361 23.545 14.197 4.633l1.761-.947 10.165 18.913z" /></symbol>
  <symbol id="file-icon-groovy" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="groovy gvy"><path fill="#26c6da" d="M19.322 2a6.5 6.5 0 0 1 4.352 1.419 4.55 4.55 0 0 1 1.685 3.662 5.82 5.82 0 0 1-1.886 4.275 6.04 6.04 0 0 1-4.34 1.846 4.15 4.15 0 0 1-2.385-.649 1.91 1.91 0 0 1-.936-1.603 1.6 1.6 0 0 1 .356-1.024 1.1 1.1 0 0 1 .861-.447q.469 0 .468.504a.79.79 0 0 0 .358.693 1.43 1.43 0 0 0 .826.245 3.1 3.1 0 0 0 2.39-1.573 5.66 5.66 0 0 0 1.154-3.39 2.64 2.64 0 0 0-.891-2.064 3.28 3.28 0 0 0-2.293-.812 6.18 6.18 0 0 0-4.086 1.736 12.9 12.9 0 0 0-3.215 4.557 13.4 13.4 0 0 0-1.233 5.36 5.86 5.86 0 0 0 1.091 3.723 3.53 3.53 0 0 0 2.905 1.372q3.058 0 5.848-4.002l2.935-.388q.546-.07.545.246a8 8 0 0 1-.423 1.24q-.421 1.097-1.152 3.668A12.7 12.7 0 0 0 26 17.72v1.66a14.2 14.2 0 0 1-4.055 2.57 10.38 10.38 0 0 1-2.764 5.931 6.7 6.7 0 0 1-4.806 2.11 3.3 3.3 0 0 1-2.012-.55 1.8 1.8 0 0 1-.718-1.514q0-2.685 5.634-5.212.532-1.766 1.152-3.507a8.6 8.6 0 0 1-2.853 2.323 7.4 7.4 0 0 1-3.48 1.01 5.46 5.46 0 0 1-4.366-2.093A8.1 8.1 0 0 1 6 15.122a11.6 11.6 0 0 1 1.966-6.426 14.7 14.7 0 0 1 5.162-4.862A12.44 12.44 0 0 1 19.322 2m-2.407 22.17q-4.055 1.875-4.054 3.695a.87.87 0 0 0 .999.97q1.964 0 3.055-4.665" /></symbol>
  <symbol id="file-icon-h" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="h"><path fill="#0288d1" d="M18.5 11a5.49 5.49 0 0 0-4.5 2.344V4H8v24h6V17a2 2 0 0 1 4 0v11h6V16.5a5.5 5.5 0 0 0-5.5-5.5" /></symbol>
  <symbol id="file-icon-handlebars" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="handlebars hbs hjs mustache"><path fill="#ff7043" d="M12.023 12a4 4 0 0 0-3.94 3.182 1 1 0 0 1-.972.818H5.229C4.446 16 4 15.552 4 15v-1H3a1 1 0 0 0-1 1v1c0 3.866 3.134 6 7 6 3.425 0 6.275-1.675 6.881-4.745.545-2.764-1.041-5.24-3.858-5.255" /><path fill="#ff7043" d="M29 14h-1v1c0 .552-.446 1-1.229 1H24.89a1 1 0 0 1-.973-.818A4 4 0 0 0 19.977 12c-2.817.016-4.403 2.491-3.858 5.255C16.725 20.325 19.575 22 23 22c3.866 0 7-2.134 7-6v-1a1 1 0 0 0-1-1" /></symbol>
  <symbol id="file-icon-haskell" viewBox="0 0 300 300" stroke="none" fill="#000" data-extensions="hs lhs"><g stroke-width="2.422"><path fill="#ef5350" d="m23.928 240.5 59.94-89.852-59.94-89.855h44.955l59.94 89.855-59.94 89.852z" /><path fill="#ffa726" d="m83.869 240.5 59.94-89.852-59.94-89.855h44.955l119.88 179.71h-44.95l-37.46-56.156-37.468 56.156z" /><path fill="#ffee58" d="m228.72 188.08-19.98-29.953h69.93v29.956h-49.95zm-29.97-44.924-19.98-29.953h99.901v29.953z" /></g></symbol>
  <symbol id="file-icon-hcl" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="hcl"><path fill="#455a64" d="M18 1.2V14h-4v-4l-4 2v16.37l4 2.43V18h4v4l4-2V3.63z" /><path fill="#455a64" d="M14 1.2 2 8.49v15.02l4 2.43v-15.2l8-4.86zm12 4.86v15.2l-8 4.86v4.68l12-7.29V8.49z" /></symbol>
  <symbol id="file-icon-hex" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="bin dat hex"><path fill="#26a69a" d="M4 8v16a2 2 0 0 0 2 2h8a2 2 0 0 0 2-2V8a2 2 0 0 0-2-2H6a2 2 0 0 0-2 2m4 14V10h4v12Zm11.999-6L18 18.001 21 21l-3 3.001L19.999 26l3.003-3 3 2.999L28 24l-3-2.999 3-3L26.001 16l-3 3z" /></symbol>
  <symbol id="file-icon-hpp" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="h++ hh hp hpp hxx inl tcc"><path fill="#0288d1" d="M28 6V2h-2v4h-6V2h-2v4h-4v2h4v4h2V8h6v4h2V8h4V6zm-15.5 5A5.49 5.49 0 0 0 8 13.344V4H2v24h6V17a2 2 0 0 1 4 0v11h6V16.5a5.5 5.5 0 0 0-5.5-5.5" /></symbol>
  <symbol id="file-icon-html" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="asp aspx htm html html_vm jshtm rhtml shtml volt xht xhtml"><path fill="#e65100" d="m4 4 2 22 10 2 10-2 2-22Zm19.72 7H11.28l.29 3h11.86l-.802 9.335L15.99 25l-6.635-1.646L8.93 19h3.02l.19 2 3.86.77 3.84-.77.29-4H8.84L8 8h16Z" /></symbol>
  <symbol id="file-icon-http" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="http rest" data-filenames="cname"><path fill="#e53935" d="M16 2a14 14 0 1 0 14 14A14 14 0 0 0 16 2m11.3 10h-5.64a22.5 22.5 0 0 0-2.705-7.616A12.03 12.03 0 0 1 27.3 12M20 16c0 .693-.037 1.357-.094 2h-7.811A22 22 0 0 1 12 16c0-.693.037-1.357.094-2h7.811c.058.643.095 1.307.095 2m-4 12c-.115 0-.226-.014-.34-.017A20.4 20.4 0 0 1 12.368 20h7.264a20.4 20.4 0 0 1-3.292 7.983c-.114.003-.225.017-.34.017m-3.632-16a20.4 20.4 0 0 1 3.292-7.983c.114-.003.225-.017.34-.017s.226.014.34.017A20.4 20.4 0 0 1 19.632 12Zm.683-7.618A22.4 22.4 0 0 0 10.339 12H4.7a12.03 12.03 0 0 1 8.35-7.618ZM4.18 14h5.91c-.052.647-.091 1.307-.091 2s.039 1.353.091 2H4.18a11.2 11.2 0 0 1 0-4m.52 6h5.638a22.4 22.4 0 0 0 2.712 7.618A12.03 12.03 0 0 1 4.7 20m14.255 7.616A22.5 22.5 0 0 0 21.661 20H27.3a12.03 12.03 0 0 1-8.344 7.616ZM27.819 18h-5.91c.052-.647.091-1.307.091-2s-.039-1.353-.091-2h5.91a11.2 11.2 0 0 1 0 4" /></symbol>
  <symbol id="file-icon-image" viewBox="0 0 16 16" stroke="none" fill="#000" data-extensions="3fr afphoto ami apx ari arw ase aseprite avif bay bmp bpg braw brk cap clip cpt cr2 cr3 crw cur data dcr dcs dds dng drf eip eps erf exr fff fpx gbr gif gpr heic heif icns ico iiq img jb2 jbig2 jfif jng jpeg jpg jxl jxr k25 kdc kra ktx ktx2 mdc mdp mef mos mrw nef nrw obm ora orf pbm pdn pef pgf pgm pic png pnm ppm ptx pxn r3d raf raw reb rw2 rwl rwz sai sr2 srf srw tga tif tiff webp x3f xcf"><path fill="#26a69a" d="M8.5 6h4l-4-4zM3.875 1H9.5l4 4v8.6c0 .773-.616 1.4-1.375 1.4h-8.25c-.76 0-1.375-.627-1.375-1.4V2.4c0-.777.612-1.4 1.375-1.4M4 13.6h8V8l-2.625 2.8L8 9.4zm1.25-7.7c-.76 0-1.375.627-1.375 1.4s.616 1.4 1.375 1.4c.76 0 1.375-.627 1.375-1.4S6.009 5.9 5.25 5.9" /></symbol>
  <symbol id="file-icon-jar" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="jar"><path fill="#f44336" d="M22 10h2v4h-2z" /><path fill="#f44336" d="M28 2H4a2 2 0 0 0-2 2v24a2 2 0 0 0 2 2h24a2 2 0 0 0 2-2V4a2 2 0 0 0-2-2m-2 12a2 2 0 0 1-2 2h-2v4a4 4 0 0 1-4 4h-8a4 4 0 0 1-4-4V8h18a2 2 0 0 1 2 2Z" /></symbol>
  <symbol id="file-icon-java" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="jav java jsp"><path fill="#f44336" d="M4 26h24v2H4zM28 4H7a1 1 0 0 0-1 1v13a4 4 0 0 0 4 4h10a4 4 0 0 0 4-4v-4h4a2 2 0 0 0 2-2V6a2 2 0 0 0-2-2m0 8h-4V6h4Z" /></symbol>
  <symbol id="file-icon-javaclass" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="class"><path fill="#1e88e5" d="M4 26h24v2H4zM28 4H7a1 1 0 0 0-1 1v13a4 4 0 0 0 4 4h10a4 4 0 0 0 4-4v-4h4a2 2 0 0 0 2-2V6a2 2 0 0 0-2-2m0 8h-4V6h4Z" /></symbol>
  <symbol id="file-icon-javascript" viewBox="0 0 16 16" stroke="none" fill="#000" data-extensions="cjs es6 esx js mjs pac" data-filenames="jakefile"><rect x="5" y="7" width="8" height="6" fill="#212121" /><path fill="#ffca28" d="M2 2v12h12V2zm6 6h1v4a1.003 1.003 0 0 1-1 1H7a1.003 1.003 0 0 1-1-1v-1h1v1h1zm3 0h2v1h-2v1h1a1.003 1.003 0 0 1 1 1v1a1.003 1.003 0 0 1-1 1h-2v-1h2v-1h-1a1.003 1.003 0 0 1-1-1V9a1.003 1.003 0 0 1 1-1" /></symbol>
  <symbol id="file-icon-javascript-map" viewBox="0 0 16 16" stroke="none" fill="#000" data-extensions="cjs.map js.map mjs.map"><g fill="#ffca28"><path d="M12 5v1h1v7H6v-1H5l-.069 2 9.069.001V5z" /><path d="M2 2v9h9V2zm3 3h1v4a1.003 1.003 0 0 1-1 1H4a1.003 1.003 0 0 1-1-1V8h1v1h1zm3 0h2v1H8v1h1a1.003 1.003 0 0 1 1 1v1a1.003 1.003 0 0 1-1 1H7V9h2V8H8a1.003 1.003 0 0 1-1-1V6a1.003 1.003 0 0 1 1-1" /></g></symbol>
  <symbol id="file-icon-jest" viewBox="0 0 32 32" stroke="none" fill="#000" data-filenames=".jestrc .jestrc.js .jestrc.json jest-e2e.config.cjs jest-e2e.config.cts jest-e2e.config.js jest-e2e.config.json jest-e2e.config.mjs jest-e2e.config.mts jest-e2e.config.ts jest-e2e.json jest-github-actions-reporter.js jest-preset.cjs jest-preset.js jest-preset.json jest-preset.mjs jest-unit.config.js jest.config.cjs jest.config.cts jest.config.js jest.config.json jest.config.mjs jest.config.mts jest.config.ts jest.e2e.config.cjs jest.e2e.config.cts jest.e2e.config.js jest.e2e.config.json jest.e2e.config.mjs jest.e2e.config.mts jest.e2e.config.ts jest.e2e.json jest.json jest.preset.cjs jest.preset.js jest.preset.json jest.preset.mjs jest.setup.js jest.setup.ts jest.teardown.js"><path fill="#f4511e" d="m21.032 8-1.878 4L20 13.998h2L22.928 12z" /><path fill="#f4511e" d="m14 2 2 8h2l3.032-6L24 10h2l2-8zm14 18h-2a4.34 4.34 0 0 1-4-4h-2a4.17 4.17 0 0 1-4.23 3.87c-1.522 2.38-5.155 4.283-7.77 5.148A4.724 4.724 0 0 1 5 20H4c-4.718 7.978 3.064 13.219 10.955 7.895C18.85 24.497 29.658 27.487 28 20" /><circle cx="7" cy="15" r="3" fill="#f4511e" /><circle cx="27" cy="15" r="3" fill="#f4511e" /><circle cx="16" cy="16" r="2" fill="#f4511e" /></symbol>
  <symbol id="file-icon-jsconfig" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="jsconfig.json" data-filenames="jsconfig.json"><path fill="#757575" d="M15 2H6a2.006 2.006 0 0 0-2 2v22a2.006 2.006 0 0 0 2 2h6v-4H6v-2h6v-2H6v-2h6v-2H6v-2h6v-2h2V4l8 8h2v-1Z" /><path fill="#ffca28" d="M12 12v18h18V12zm8 12a2.006 2.006 0 0 1-2 2h-2a2.006 2.006 0 0 1-2-2v-2h2v2h2v-8h2zm8-6h-4v2h2a2.006 2.006 0 0 1 2 2v2a2.006 2.006 0 0 1-2 2h-4v-2h4v-2h-2a2.006 2.006 0 0 1-2-2v-2a2.006 2.006 0 0 1 2-2h4z" /></symbol>
  <symbol id="file-icon-json" viewBox="0 -960 960 960" stroke="none" fill="#000" data-extensions="geojson har json json5 jsonc jsonl jsonld ndjson ts.map tsbuildinfo webmanifest" data-filenames=".esformatter .jsbeautifyrc .jscsrc .jshintrc .whitesource cdp.pid composer.lock"><path fill="#f9a825" d="M560-160v-80h120q17 0 28.5-11.5T720-280v-80q0-38 22-69t58-44v-14q-36-13-58-44t-22-69v-80q0-17-11.5-28.5T680-720H560v-80h120q50 0 85 35t35 85v80q0 17 11.5 28.5T840-560h40v160h-40q-17 0-28.5 11.5T800-360v80q0 50-35 85t-85 35zm-280 0q-50 0-85-35t-35-85v-80q0-17-11.5-28.5T120-400H80v-160h40q17 0 28.5-11.5T160-600v-80q0-50 35-85t85-35h120v80H280q-17 0-28.5 11.5T240-680v80q0 38-22 69t-58 44v14q36 13 58 44t22 69v80q0 17 11.5 28.5T280-240h120v80z" /></symbol>
  <symbol id="file-icon-julia" viewBox="0 0 50 50" stroke="none" fill="#000" data-extensions="jl"><g transform="translate(.21 -247.01)"><circle cx="13.497" cy="281.63" r="9.555" fill="#c62828" /><circle cx="36.081" cy="281.63" r="9.555" fill="#7e57c2" /><circle cx="24.722" cy="262.39" r="9.555" fill="#388e3c" /></g></symbol>
  <symbol id="file-icon-jupyter" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="ipynb"><path fill="#f57c00" d="M6.2 18a22.7 22.7 0 0 0 9.8 2 22.7 22.7 0 0 0 9.8-2 10.002 10.002 0 0 1-19.6 0m19.6-4a22.7 22.7 0 0 0-9.8-2 22.7 22.7 0 0 0-9.8 2 10.002 10.002 0 0 1 19.6 0" /><circle cx="27" cy="5" r="3" fill="#757575" /><circle cx="5" cy="27" r="3" fill="#9e9e9e" /><circle cx="5" cy="5" r="3" fill="#616161" /></symbol>
  <symbol id="file-icon-key" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="asc gpg key passwd pem pub secret sha256 sha256sum sha256sums shasum" data-filenames=".htpasswd .secrets sha256sums"><path fill="#26a69a" d="M30 14H17.738a8 8 0 1 0 0 4H24v4h4v-4h2Zm-20 5a3 3 0 1 1 3-3 3.003 3.003 0 0 1-3 3" /></symbol>
  <symbol id="file-icon-kotlin" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="kt kts"><defs><linearGradient id="file-icon-kotlin-a" x1="1.725" x2="22.185" y1="22.67" y2="1.982" gradientTransform="translate(1.306 1.129)scale(.89324)" gradientUnits="userSpaceOnUse"><stop offset="0" stop-color="#7c4dff" /><stop offset=".5" stop-color="#d500f9" /><stop offset="1" stop-color="#ef5350" /></linearGradient></defs><path fill="url(#file-icon-kotlin-a)" d="M2.975 2.976v18.048h18.05v-.03l-4.478-4.511-4.48-4.515 4.48-4.515 4.443-4.477z" /></symbol>
  <symbol id="file-icon-less" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="less"><path fill="#0277bd" d="M8 3a2 2 0 0 0-2 2v4a2 2 0 0 1-2 2H3v2h1a2 2 0 0 1 2 2v4a2 2 0 0 0 2 2h2v-2H8v-5a2 2 0 0 0-2-2 2 2 0 0 0 2-2V5h2V3m6 0a2 2 0 0 1 2 2v4a2 2 0 0 0 2 2h1v2h-1a2 2 0 0 0-2 2v4a2 2 0 0 1-2 2h-2v-2h2v-5a2 2 0 0 1 2-2 2 2 0 0 1-2-2V5h-2V3z" /></symbol>
  <symbol id="file-icon-lib" viewBox="0 0 24 24" stroke="none" fill="none" data-extensions="a lib"><path d="M0 0h24v24H0z" /><path fill="#8bc34a" d="M4 6H2v14c0 1.1.9 2 2 2h14v-2H4zm16-4H8c-1.1 0-2 .9-2 2v12c0 1.1.9 2 2 2h12c1.1 0 2-.9 2-2V4c0-1.1-.9-2-2-2m0 14H8V4h12zM10 9h8v2h-8zm0 3h4v2h-4zm0-6h8v2h-8z" /></symbol>
  <symbol id="file-icon-license" viewBox="0 0 16 16" stroke="none" fill="#000" data-filenames="copying copying.md copying.rst copying.txt copyright copyright.md copyright.rst copyright.txt licence licence-agpl licence-apache licence-bsd licence-gpl licence-lgpl licence-mit licence.md licence.rst licence.txt license license-agpl license-apache license-bsd license-gpl license-lgpl license-mit license.md license.rst license.txt"><path fill="#ff5722" d="M8 1a5.5 5.5 0 0 0-4 9.26V15l4-1.5 4 1.5v-4.74A5.49 5.49 0 0 0 8 1m0 1.5a4 4 0 1 1 0 8 4 4 0 0 1 0-8m0 2a2 2 0 1 0 0 4 2 2 0 0 0 0-4" /></symbol>
  <symbol id="file-icon-lisp" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="cl fast lisp lsp"><path fill="#ef5350" d="M16 2a14 14 0 1 0 14 14A14.003 14.003 0 0 0 16 2m8.93 20.43a11 11 0 0 1-7.19 4.43 6.094 6.094 0 0 1-4.79-5.9v-.05a5 5 0 0 1 .04-.66 7.95 7.95 0 0 1 2.3-4.95 5.99 5.99 0 0 0-2.23-9.9 11.004 11.004 0 0 1 11.87 17.03" /></symbol>
  <symbol id="file-icon-lock" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="lock" data-filenames="security security.md security.txt"><path fill="#ffd54f" d="M25 12h-3V8a6 6 0 0 0-12 0v4H7a1 1 0 0 0-1 1v16a1 1 0 0 0 1 1h18a1 1 0 0 0 1-1V13a1 1 0 0 0-1-1M14 8a2 2 0 0 1 4 0v4h-4Zm2 17a4 4 0 1 1 4-4 4 4 0 0 1-4 4" /></symbol>
  <symbol id="file-icon-log" viewBox="0 0 24 24" stroke="none" fill="none" data-extensions="log"><path d="M0 0h24v24H0z" /><path fill="#afb42b" d="M19 5v9h-5v5H5V5zm0-2H5c-1.1 0-2 .9-2 2v14c0 1.1.9 2 2 2h10l6-6V5c0-1.1-.9-2-2-2m-7 11H7v-2h5zm5-4H7V8h10z" /></symbol>
  <symbol id="file-icon-lua" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="lua" data-filenames=".luacheckrc"><path fill="#42a5f5" d="M30 6a3.86 3.86 0 0 1-1.167 2.833 4.024 4.024 0 0 1-5.666 0A3.86 3.86 0 0 1 22 6a3.86 3.86 0 0 1 1.167-2.833 4.024 4.024 0 0 1 5.666 0A3.86 3.86 0 0 1 30 6m-9.208 5.208A10.6 10.6 0 0 0 13 8a10.6 10.6 0 0 0-7.792 3.208A10.6 10.6 0 0 0 2 19a10.6 10.6 0 0 0 3.208 7.792A10.6 10.6 0 0 0 13 30a10.6 10.6 0 0 0 7.792-3.208A10.6 10.6 0 0 0 24 19a10.6 10.6 0 0 0-3.208-7.792m-1.959 7.625a4.024 4.024 0 0 1-5.666 0 4.024 4.024 0 0 1 0-5.666 4.024 4.024 0 0 1 5.666 0 4.024 4.024 0 0 1 0 5.666" /></symbol>
  <symbol id="file-icon-makefile" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="mk" data-filenames="gnumakefile kbuild makefile"><path fill="#ef5350" d="m29.5 24.02-1.6-.92a4.4 4.4 0 0 0 .09-.9A1.3 1.3 0 0 0 28 22a5.6 5.6 0 0 0-.1-1.1l1.6-.92a.493.493 0 0 0 .18-.68l-1.5-2.6a.45.45 0 0 0-.18-.18V6.01a2.006 2.006 0 0 0-2-2H4a2.006 2.006 0 0 0-2 2V22a2.006 2.006 0 0 0 2 2h10.53l-.03.02a.493.493 0 0 0-.18.68l1.5 2.6a.493.493 0 0 0 .68.18l1.6-.92a5.9 5.9 0 0 0 1.9 1.09v1.85a.495.495 0 0 0 .5.5h3a.495.495 0 0 0 .5-.5v-1.85a5.9 5.9 0 0 0 1.9-1.09l1.6.92a.493.493 0 0 0 .68-.18l1.5-2.6a.493.493 0 0 0-.18-.68M24 22.01a1.99 1.99 0 0 1-.88 1.65l-.18.11a2.04 2.04 0 0 1-1.88 0l-.18-.11a1.99 1.99 0 0 1-.88-1.65V22a2 2 0 0 1 .88-1.66l.18-.11a2.04 2.04 0 0 1 1.88 0l.18.11A2 2 0 0 1 24 22Zm2-4.63-.1.06a5.9 5.9 0 0 0-1.9-1.09V14.5a.495.495 0 0 0-.5-.5h-3a.495.495 0 0 0-.5.5v1.85a5.9 5.9 0 0 0-1.9 1.09l-1.6-.92a.493.493 0 0 0-.68.18l-1.5 2.6a.493.493 0 0 0 .18.68l1.6.92A5.6 5.6 0 0 0 16 22v.01L4 22V10.01h22Z" /></symbol>
  <symbol id="file-icon-markdown" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="copilotmd litcoffee markdn markdown md mdown mdtext mdtxt mdwn mkd mkdn ronn rst workbook"><path fill="#42a5f5" d="m14 10-4 3.5L6 10H4v12h4v-6l2 2 2-2v6h4V10zm12 6v-6h-4v6h-4l6 8 6-8z" /></symbol>
  <symbol id="file-icon-maven" viewBox="0 0 24 24" stroke="none" fill="#000" data-filenames="jvm.config maven.config pom.xml"><defs><linearGradient id="file-icon-maven-a" x1=".125" x2="0" y1="1" y2="0"><stop offset="0%" stop-color="#ab47bc" /><stop offset="37.5%" stop-color="#ab47bc" /><stop offset="37.501%" stop-color="#d32f2f" /><stop offset="54.25%" stop-color="#d32f2f" /><stop offset="54.251%" stop-color="#ff7043" /><stop offset="69.75%" stop-color="#ff7043" /><stop offset="69.751%" stop-color="#ffa726" /><stop offset="100%" stop-color="#ffa726" /></linearGradient></defs><path fill="url(#file-icon-maven-a)" d="M22 2s-7.64-.37-13.66 7.88C3.72 16.21 2 22 2 22l1.94-1c1.44-2.5 2.19-3.53 3.6-5 2.53.74 5.17.65 7.46-2-2-.56-3.6-.43-5.96-.19C11.69 12 13.5 11.6 16 12l1-2c-1.8-.34-3-.37-4.78.04C14.19 8.65 15.56 7.87 18 8l1.11-1.73c-1.53-.06-2.4-.02-4.19.3 1.61-1.46 3.08-2.12 5.22-2.25 0 0 1.05-1.89 1.86-2.32" /></symbol>
  <symbol id="file-icon-mdx" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="mdx"><path fill="#ffca28" d="m14 10-4 3.5L6 10H4v12h4v-6l2 2 2-2v6h4V10zm12 6v-6h-4v6h-4l6 8 6-8z" /></symbol>
  <symbol id="file-icon-mermaid" viewBox="0 0 64 64" stroke="none" fill="#000" data-extensions="mermaid mmd"><path fill="#ff4081" d="M56.954 11.425C45.907 10.952 35.763 17.749 32 28.146 28.236 17.749 18.093 10.952 7.046 11.425a25.46 25.46 0 0 0 11.073 22.072 13.66 13.66 0 0 1 5.92 11.286v7.815h15.924v-7.815a13.66 13.66 0 0 1 5.92-11.286 25.44 25.44 0 0 0 11.072-22.072z" /></symbol>
  <symbol id="file-icon-next" viewBox="0 0 32 32" stroke="none" fill="#000" data-filenames="next.config.js next.config.mjs next.config.mts next.config.ts"><path fill="#455a64" d="M16 2a14 14 0 1 0 5.816 26.723L12 14v9a1 1 0 0 1-1 1H9a1 1 0 0 1-1-1V9a1 1 0 0 1 1-1h2.434a1 1 0 0 1 .857.486l11.491 19.15A14 14 0 0 0 16 2m8 16h-4V9a1 1 0 0 1 1-1h2a1 1 0 0 1 1 1Z" /></symbol>
  <symbol id="file-icon-nginx" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="nginx nginxconf nginxconfig" data-filenames="nginx.conf"><path fill="#43a047" d="M16 0 2 8v16l14 8 14-8V8Zm8 23a1 1 0 0 1-1 1h-2.52a1 1 0 0 1-.78-.375L12 14v9a1 1 0 0 1-1 1H9a1 1 0 0 1-1-1V9a1 1 0 0 1 1-1h2.52a1 1 0 0 1 .78.375L20 18V9a1 1 0 0 1 1-1h2a1 1 0 0 1 1 1Z" /></symbol>
  <symbol id="file-icon-nim" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="nim nimble"><path fill="#ffca28" d="M6 24h20v2a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2zM30 6l-9 9-5-11-5 11-9-9 4 14h20z" /></symbol>
  <symbol id="file-icon-nix" viewBox="0 0 500 500" stroke="none" fill="#000" data-extensions="nix"><g stroke-width=".395"><path fill="#1976d2" d="M133.347 451.499c0-.295-2.752-5.283-6.116-11.084s-6.116-10.776-6.116-11.055 9.514-16.889 21.143-36.912c11.629-20.022 21.323-36.798 21.542-37.279.346-.76-1.608-4.363-14.896-27.466-8.412-14.625-15.294-26.785-15.294-27.023 0-.5 24.46-43.501 25.206-44.31.414-.45.592-.384 1.078.395.32.513 16.876 29.256 36.791 63.87 62.62 108.85 74.852 130.01 75.41 130.46.3.242.544.554.544.694s-11.836.21-26.302.154c-23.023-.09-26.313-.175-26.393-.694-.11-.714-27.662-48.825-28.86-50.392-.746-.978-.906-1.035-1.426-.51-.688.696-28.954 49.323-29.49 50.733l-.364.96h-13.23c-10.895 0-13.228-.095-13.228-.538zm167.58-125.61c-.134-.216 1.189-2.863 2.939-5.882 6.924-11.944 84.29-145.75 96.49-166.88 7.143-12.371 13.143-22.465 13.334-22.433.362.062 25.86 43.105 25.86 43.655 0 .174-6.761 11.952-15.025 26.173-8.46 14.557-14.932 26.104-14.81 26.421.185.483 4.563.564 30.213.564h29.996l.957 1.48c.527.814 3.296 5.547 6.155 10.518s5.45 9.29 5.757 9.597c.705.705.703.724-.16 1.572-.396.388-3.36 5.323-6.588 10.965-3.228 5.643-6.056 10.387-6.285 10.543s-19.695.171-43.256.034l-42.84-.249-.803 1.15c-.442.632-7.505 12.736-15.696 26.897l-14.892 25.747h-15.486c-8.518 0-20.015.116-25.551.259-6.55.168-10.15.121-10.308-.135zm-133.75-157.86c-56.373-.055-102.5-.182-102.5-.282s5.617-10.132 12.481-22.294L89.64 123.34h30.332c27.113 0 30.332-.065 30.332-.611 0-.336-6.659-12.228-14.797-26.427s-14.797-25.917-14.797-26.04 2.682-4.853 5.96-10.51 6.003-10.578 6.056-10.934c.086-.586 1.375-.648 13.572-.648 7.412 0 13.463.143 13.446.317-.018.174.22.707.53 1.184.31.476 9.763 16.937 21.007 36.578 11.244 19.64 20.71 36.022 21.036 36.4.554.647 2.549.691 31.428.691h30.837l12.896 22.145c7.093 12.18 12.8 22.301 12.682 22.492-.117.19-4.776.303-10.352.249-5.575-.054-56.26-.143-112.63-.198z" /><path fill="#64b5f6" d="M23.046 238.939c-6.098 10.563-6.69 11.711-6.224 12.078.282.224 3.18 5.044 6.44 10.712s6.016 10.355 6.123 10.417c.106.061 13.585.153 29.95.204 16.367.052 29.994.23 30.285.399.473.273-1.08 3.094-14.637 26.574l-15.166 26.269 12.907 21.865c7.1 12.026 12.982 21.906 13.068 21.956s23.257-39.831 51.492-88.624c11.352-19.617 21.214-36.64 30.37-52.442 23.308-40.452 30.68-53.468 30.73-54.132-1.096-.11-6.141-.187-13.006-.216-3.945-.01-7.82-.02-12.75-.002l-25.341.092-15.42 26.706c-14.256 24.693-15.445 26.663-16.278 26.86l-.023.037c-.012.003-1.622-.001-1.826 0-4.29.062-20.453.063-40.226-.01-22.632-.082-41.615-.125-42.183-.096-.567.03-1.147-.03-1.29-.132-.141-.102-3.29 5.066-6.996 11.485zm205.16-190.3c-.123.149 5.62 10.392 12.761 22.763 12.2 21.131 89.393 155.03 96.276 167 1.503 2.613 2.92 4.803 3.443 5.348.9-1.249 3.532-5.63 7.954-13.219a1343 1343 0 0 1 10.05-17.76l6.606-11.443c.691-1.403.753-1.818.652-2.117-.161-.48-6.903-12.332-14.982-26.337-8.078-14.005-14.824-25.849-14.99-26.32a.73.73 0 0 1-.01-.366l-.426-.913 21.636-36.976c3.69-6.307 6.425-11.042 9.471-16.29 9.158-15.948 12.036-21.189 11.895-21.55-.126-.324-2.7-4.83-5.72-10.017-3.021-5.185-5.845-10.148-6.275-11.026-.483-.987-.734-1.364-1.1-1.456-.054.014-.083.018-.144.035-.42.112-5.455.195-11.19.185s-11.22.024-12.187.073l-1.76.089-14.998 25.978c-12.824 22.212-15.084 25.964-15.595 25.883-.024-.004-.15-.189-.235-.301-.109.066-.2.09-.271.05-.256-.148-7.144-11.902-15.306-26.119L279.4 48.817c-.116-.186-.444-.744-.458-.752-.476-.275-50.502.287-50.737.57zm-18.646 283.09c-.047.109-.026.262.043.48.328 1.05 25.338 43.735 25.772 43.985.206.119 14.178.239 31.05.266 26.65.044 30.749.152 31.234.832.307.43 9.987 17.214 21.513 37.296s21.152 36.627 21.394 36.767 5.926.243 12.633.23c6.705-.013 12.4.099 12.657.246.131.076.381-.141.851-.795l6.008-10.406c5.234-9.065 6.62-11.684 6.294-11.888-.575-.36-15.597-26.643-23.859-41.482-3.09-5.45-5.37-9.516-5.44-9.774-.196-.712-.066-.822 1.155-.98 1.956-.252 57.397-.057 58.071.205.237.092.79-.569 2.593-3.497 1.866-3.067 5.03-8.524 11.001-18.866 7.22-12.505 13.043-22.784 12.941-22.843s-.77-.051-1.489.016l-.046.001c-4.451.204-33.918.203-149.74.025-38.96-.06-69.786-.09-71.912-.072-1.12.01-2.095.076-2.66.172a.3.3 0 0 0-.062.083z" /></g></symbol>
  <symbol id="file-icon-nodejs" viewBox="0 0 32 32" stroke="none" fill="#000" data-filenames=".esmrc .node-version .nvmrc package.json"><path fill="#8bc34a" d="M16 20.003v2h4a2 2 0 0 0 2-2v-2a2 2 0 0 0-2-2h-2v-2h4v-2h-4a2 2 0 0 0-2 2v2a2 2 0 0 0 2 2h2v2Z" /><path fill="#8bc34a" d="m16 3.003-12 7v14l4 2h6v-13.5a.5.5 0 0 0-.5-.5h-1a.5.5 0 0 0-.5.5v11.5H8l-2-1.034V11.15l10-5.833 10 5.833v11.703l-10 5.833-1.745-1.022L13 29.253l3 1.75 12-7v-14Z" /></symbol>
  <symbol id="file-icon-npm" viewBox="0 0 32 32" stroke="none" fill="#000" data-filenames=".npmignore .npmrc package-lock.json"><path fill="#e53935" d="M4 4v24h24V4Zm20 20h-4V12h-4v12H8V8h16Z" /></symbol>
  <symbol id="file-icon-nuxt" viewBox="0 0 32 32" stroke="none" fill="#000" data-filenames=".nuxtignore .nuxtrc nuxt.config.js nuxt.config.ts"><path fill="#00e676" d="m30.27 23-6.93-12a1.98 1.98 0 0 0-1.73-1 1.96 1.96 0 0 0-1.73 1l-2.27 3.93-3.88-6.71a1.996 1.996 0 0 0-3.46 0L1.73 23a2 2 0 0 0 1.73 3h8.915a6 6 0 0 0 5.197-3.001L21.61 16l3.46 6h-2.31l-2.31 4h8.09a2 2 0 0 0 1.73-3m-17.896-1H6.93L12 13.22l3.3 5.71-1.193 2.069A2 2 0 0 1 12.374 22" /></symbol>
  <symbol id="file-icon-objective-c" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="m"><path fill="#ffab40" d="M19.563 22A5.57 5.57 0 0 1 14 16.437v-2.873A5.57 5.57 0 0 1 19.563 8H24V2h-4.437A11.563 11.563 0 0 0 8 13.563v2.873A11.564 11.564 0 0 0 19.563 28H24v-6Z" /></symbol>
  <symbol id="file-icon-objective-cpp" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="mm"><path fill="#ffab40" d="M28 14v-4h-2v4h-6v-4h-2v4h-4v2h4v4h2v-4h6v4h2v-4h4v-2z" /><path fill="#ffab40" d="M13.563 22A5.57 5.57 0 0 1 8 16.437v-2.873A5.57 5.57 0 0 1 13.563 8H18V2h-4.437A11.563 11.563 0 0 0 2 13.563v2.873A11.564 11.564 0 0 0 13.563 28H18v-6Z" /></symbol>
  <symbol id="file-icon-ocaml" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="cmx ml mli"><path d="m12.019 15.021.003-.008c-.005-.021-.006-.026-.003.008" /><path fill="#ff9800" d="M4.51 3.273a2.523 2.523 0 0 0-2.524 2.523V11.3c.361-.13.88-.898 1.043-1.085.285-.327.337-.743.478-1.006C3.83 8.612 3.886 8.2 4.62 8.2c.342 0 .478.08.71.39.16.216.438.615.568.882.15.307.396.724.503.808q.122.095.233.137c.119.044.218-.037.297-.1.102-.082.145-.247.24-.467.135-.317.283-.697.367-.83.146-.23.195-.501.352-.633.232-.195.535-.208.618-.225.466-.092.677.225.907.43.15.133.355.403.5.765.114.283.26.544.32.707.059.158.203.41.289.713.077.275.286.486.365.616 0 0 .121.34.858.65.16.067.482.176.674.246.32.116.63.101 1.025.054.281 0 .434-.408.562-.734.075-.193.148-.745.197-.902.048-.153-.064-.27.031-.405.112-.156.178-.164.242-.368.138-.436.936-.458 1.384-.458.374 0 .327.363.96.239.364-.072.714.046 1.1.149.324.086.63.184.812.398.119.139.412.834.113.863.029.035.05.099.104.134-.067.262-.357.075-.518.041-.217-.045-.37.007-.583.101-.363.162-.894.143-1.21.407-.27.223-.269.721-.394 1 0 0-.348.895-1.106 1.443-.194.14-.574.477-1.4.605a5.3 5.3 0 0 1-1.1.043c-.186-.009-.362-.018-.549-.02-.11-.002-.48-.013-.461.022l-.041.103.024.138c.015.083.019.149.022.225.006.157-.013.32-.005.478.017.328.138.627.154.958.017.368.199.758.375 1.059.067.114.169.128.213.269.052.161.003.333.028.505.1.668.292 1.366.592 1.97l.008.014c.371-.062.743-.196 1.226-.267.885-.132 2.115-.064 2.906-.138 2-.188 3.085.82 4.882.407V5.796a2.523 2.523 0 0 0-2.523-2.523zm-.907 11.144q-.022 0-.046.003c-.159.025-.313.08-.412.24-.08.13-.108.355-.164.505-.064.175-.176.338-.274.505-.18.305-.504.581-.644.879-.028.06-.053.13-.076.2v3.402c.163.028.333.062.524.113 1.407.375 1.75.407 3.13.25l.13-.018c.105-.22.187-.968.255-1.2.054-.178.127-.32.155-.5.026-.173-.003-.337-.017-.493-.04-.393.285-.533.44-.87.14-.304.22-.651.336-.963.11-.298.284-.721.579-.872-.036-.041-.617-.06-.772-.076a5 5 0 0 1-.5-.07c-.314-.064-.656-.126-.965-.2a10 10 0 0 1-.947-.328c-.298-.138-.503-.497-.732-.507m5.737.83c-.74.149-.97.876-1.32 1.451-.192.319-.396.59-.548.928-.14.312-.128.657-.368.924a2.55 2.55 0 0 0-.528.922c-.023.067-.088.776-.158.943l1.101-.078c1.026.07.73.464 2.332.378l2.529-.078a7 7 0 0 0-.228-.588c-.07-.147-.16-.434-.218-.56a3.5 3.5 0 0 0-.309-.526c-.184-.215-.227-.23-.28-.503-.095-.473-.344-1.33-.637-1.923-.151-.306-.403-.562-.634-.784-.2-.195-.655-.522-.734-.505z" /></symbol>
  <symbol id="file-icon-pascal" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="pas"><path fill="#0288d1" d="m8.863 14.765-1.158 6.597H3.937L7.191 2.637l6.559.013q3.035 0 4.77 1.685 1.737 1.685 1.518 4.398-.205 2.752-2.302 4.398-2.083 1.646-5.324 1.646zm.527-3.125 3.138.026q1.517 0 2.52-.785 1.003-.784 1.196-2.122t-.437-2.135q-.617-.797-1.839-.848l-3.55-.013z" /></symbol>
  <symbol id="file-icon-pdf" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="pdf"><path fill="#ef5350" d="M13 9h5.5L13 3.5zM6 2h8l6 6v12a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2m4.93 10.44c.41.9.93 1.64 1.53 2.15l.41.32c-.87.16-2.07.44-3.34.93l-.11.04.5-1.04c.45-.87.78-1.66 1.01-2.4m6.48 3.81c.18-.18.27-.41.28-.66.03-.2-.02-.39-.12-.55-.29-.47-1.04-.69-2.28-.69l-1.29.07-.87-.58c-.63-.52-1.2-1.43-1.6-2.56l.04-.14c.33-1.33.64-2.94-.02-3.6a.85.85 0 0 0-.61-.24h-.24c-.37 0-.7.39-.79.77-.37 1.33-.15 2.06.22 3.27v.01c-.25.88-.57 1.9-1.08 2.93l-.96 1.8-.89.49c-1.2.75-1.77 1.59-1.88 2.12-.04.19-.02.36.05.54l.03.05.48.31.44.11c.81 0 1.73-.95 2.97-3.07l.18-.07c1.03-.33 2.31-.56 4.03-.75 1.03.51 2.24.74 3 .74.44 0 .74-.11.91-.3m-.41-.71.09.11c-.01.1-.04.11-.09.13h-.04l-.19.02c-.46 0-1.17-.19-1.9-.51.09-.1.13-.1.23-.1 1.4 0 1.8.25 1.9.35M7.83 17c-.65 1.19-1.24 1.85-1.69 2 .05-.38.5-1.04 1.21-1.69zm3.02-6.91c-.23-.9-.24-1.63-.07-2.05l.07-.12.15.05c.17.24.19.56.09 1.1l-.03.16-.16.82z" /></symbol>
  <symbol id="file-icon-perl" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="pm pod psgi raku t"><path fill="#ba68c8" d="M11.057 2.981c.537.735.028 1.653.141 2.472a3.42 3.42 0 0 1-1.03 2.415c-1.414 1.625-3.165 3.038-4.097 5.03a5.28 5.28 0 0 0 1.412 5.847c.706.735 1.54 1.342 2.472 1.738.17.805-1.088.184-1.455 0A6.7 6.7 0 0 1 4.361 16.4a5.44 5.44 0 0 1 .904-5.368c1.272-1.61 3.136-2.543 4.662-3.857.565-.55 1.003-1.3.932-2.119.156-.678-.254-1.469.212-2.09zm-.07 18.929c-.17.198-.467.325-.495.24-.042-.085.212-.127.381-.325.17-.183.127-.522.24-.522.1 0 .043.395-.14.607zm2.16 0c.17.198.453.31.495.24.028-.085-.212-.141-.395-.339-.156-.184-.113-.523-.24-.523-.085 0-.029.41.14.608zm-1.03.48c-.1 0-.071-.296-.071-.65 0-.367-.028-.663.07-.663.085 0 .057.296.057.663 0 .354.014.65-.057.65m-.495-20.765c.34.24.254 2.077.254 3.136 0 1.653.184 3.376-.805 4.916-.96 1.497-2.048 3.108-1.95 4.972.1 1.837.99 3.504 2.148 5.043.664.876-.353.509-.876.085a7.2 7.2 0 0 1-2.755-5.664c.142-1.907 1.597-3.348 2.628-4.803.805-1.13 1.186-1.879 1.215-3.645.028-1.412-.142-3.531.042-3.983.014-.043.07-.1.099-.057m.537 2.232c-.085 0-.043.396.028.72.424 2.26-.198 4.52-.749 6.682a12.77 12.77 0 0 0 .283 7.826c.607 1.568 1.71.791 2.161 1.568.34.593 1.272.198 1.978-.141 2.232-1.102 4.012-3.108 4.11-5.566.029-.494 0-.989-.07-1.497-.283-1.837-1.78-3.065-3.15-4.083-1.215-.89-2.74-1.483-3.659-2.613-.523-.65-.297-1.638-.381-2.458-.043-.452-.255-.042-.382-.268-.084-.127-.14-.17-.17-.17zm.72 3.616c.057 0 .17.071.325.226a20 20 0 0 0 2.161 1.921c1.272.961 2.43 2.091 2.967 3.504.339.875.339 1.836.226 2.74-.184 1.384-1.187 2.444-2.119 3.404-.339.354-1.06.791-1.074.678-.084-.367.763-1.172 1.159-1.695A5.93 5.93 0 0 0 16 10.962c-1.102-1.214-2.317-1.907-2.995-3.08-.14-.253-.183-.409-.113-.409z" /></symbol>
  <symbol id="file-icon-php" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="ctp php php4 php5 phtml"><path fill="#1e88e5" d="M12 18.08c-6.63 0-12-2.72-12-6.08s5.37-6.08 12-6.08S24 8.64 24 12s-5.37 6.08-12 6.08m-5.19-7.95c.54 0 .91.1 1.09.31.18.2.22.56.13 1.03-.1.53-.29.87-.58 1.09q-.42.33-1.29.33h-.87l.53-2.76zm-3.5 5.55h1.44l.34-1.75h1.23c.54 0 .98-.06 1.33-.17.35-.12.67-.31.96-.58.24-.22.43-.46.58-.73.15-.26.26-.56.31-.88.16-.78.05-1.39-.33-1.82-.39-.44-.99-.65-1.82-.65H4.59zm7.25-8.33-1.28 6.58h1.42l.74-3.77h1.14c.36 0 .6.06.71.18s.13.34.07.66l-.57 2.93h1.45l.59-3.07c.13-.62.03-1.07-.27-1.36-.3-.27-.85-.4-1.65-.4h-1.27L12 7.35zM18 10.13c.55 0 .91.1 1.09.31.18.2.22.56.13 1.03-.1.53-.29.87-.57 1.09-.29.22-.72.33-1.3.33h-.85l.5-2.76zm-3.5 5.55h1.44l.34-1.75h1.22c.55 0 1-.06 1.35-.17.35-.12.65-.31.95-.58.24-.22.44-.46.58-.73.15-.26.26-.56.32-.88.15-.78.04-1.39-.34-1.82-.36-.44-.99-.65-1.82-.65h-2.75z" /></symbol>
  <symbol id="file-icon-playwright" viewBox="0 0 24 24" stroke="none" fill="#000" data-filenames="playwright-ct.config.cjs playwright-ct.config.cts playwright-ct.config.js playwright-ct.config.mjs playwright-ct.config.mts playwright-ct.config.ts playwright.config.base.cjs playwright.config.base.cts playwright.config.base.js playwright.config.base.mjs playwright.config.base.mts playwright.config.base.ts playwright.config.cjs playwright.config.cts playwright.config.js playwright.config.mjs playwright.config.mts playwright.config.ts"><path fill="#ef5350" d="M9.708 15.968v-1.429l-3.97 1.125s.294-1.703 2.364-2.291a3.45 3.45 0 0 1 1.605-.091v-5.86h1.988a12 12 0 0 0-.601-1.541c-.291-.591-.589-.2-1.266.367-.477.398-1.682 1.248-3.495 1.737s-3.278.359-3.89.253c-.867-.15-1.321-.341-1.278.32.037.58.175 1.483.492 2.673.688 2.58 2.957 7.55 7.245 6.395 1.12-.302 1.91-.898 2.459-1.66H9.708zm-6.404-4.701 3.047-.803s-.09 1.173-1.232 1.474-1.816-.671-1.816-.671z" /><path fill="#4caf50" d="M21.178 7.49c-.792.14-2.694.312-5.042-.318-2.35-.63-3.908-1.729-4.526-2.246-.876-.733-1.26-1.244-1.64-.473-.335.68-.763 1.786-1.178 3.337-.898 3.354-1.57 10.432 3.985 11.921s8.512-4.978 9.41-8.333c.416-1.548.597-2.72.647-3.477.058-.857-.53-.608-1.656-.41zm-11.162 2.776s.875-1.363 2.36-.94c1.486.422 1.6 2.065 1.6 2.065zm3.624 6.11c-2.611-.765-3.014-2.848-3.014-2.848l7.016 1.962s-1.416 1.64-4.002.886m2.482-4.28s.874-1.362 2.358-.938 1.602 2.065 1.602 2.065z" /></symbol>
  <symbol id="file-icon-pnpm" viewBox="0 0 32 32" stroke="none" fill="#000" data-filenames=".pnpmfile.cjs pnpm-lock.yaml pnpm-workspace.yaml"><path fill="#757575" d="M2 22h8v8H2zm10 0h8v8h-8zm10 0h8v8h-8zM12 12h8v8h-8z" /><path fill="#ffb300" d="M2 2h8v8H2zm10 0h8v8h-8zm10 0h8v8h-8zm0 10h8v8h-8z" /></symbol>
  <symbol id="file-icon-postcss" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="pcss sss" data-filenames=".postcssrc .postcssrc.cjs .postcssrc.cts .postcssrc.js .postcssrc.json .postcssrc.json5 .postcssrc.jsonc .postcssrc.mjs .postcssrc.mts .postcssrc.toml .postcssrc.ts .postcssrc.yaml .postcssrc.yml postcss.config.cjs postcss.config.cts postcss.config.js postcss.config.json postcss.config.json5 postcss.config.jsonc postcss.config.mjs postcss.config.mts postcss.config.toml postcss.config.ts postcss.config.yaml postcss.config.yml"><path fill="#e53935" d="M20 12v8h-8v-8zm2-2H10v12h12z" /><path fill="#e53935" d="M16 5.488 26.159 20H5.84zM16 2 2 22h28z" /><path fill="#e53935" d="M16 13a3 3 0 1 1-3 3 3.003 3.003 0 0 1 3-3m0-2a5 5 0 1 0 5 5 5 5 0 0 0-5-5" /><path fill="#e53935" d="M16 4A12 12 0 1 1 4 16 12.014 12.014 0 0 1 16 4m0-2a14 14 0 1 0 14 14A14 14 0 0 0 16 2" /></symbol>
  <symbol id="file-icon-powerpoint" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="odp potm potx ppa ppam pps ppsm ppsx ppt pptm pptx"><path fill="#e64a19" d="M6 2h8l6 6v12a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2m7 1.5V9h5.5zM8 11v2h1v6H8v1h4v-1h-1v-2h2a3 3 0 0 0 3-3 3 3 0 0 0-3-3zm5 2a1 1 0 0 1 1 1 1 1 0 0 1-1 1h-2v-2z" /></symbol>
  <symbol id="file-icon-powershell" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="ps1 ps1xml psc1 psd1 psm1 psrc pssc"><path fill="#03a9f4" d="M29.07 6H7.677A1.535 1.535 0 0 0 6.24 7.113l-4.2 17.774A.852.852 0 0 0 2.93 26h21.393a1.535 1.535 0 0 0 1.436-1.113L29.96 7.112A.852.852 0 0 0 29.07 6M8.626 23.797a1.4 1.4 0 0 1-1.814-.31l-.007-.009a1.075 1.075 0 0 1 .315-1.599l9.6-6.061-6.102-5.852-.01-.01a1.068 1.068 0 0 1 .084-1.625l.037-.03a1.38 1.38 0 0 1 1.8.07l7.233 6.957a1.1 1.1 0 0 1 .236.739 1.08 1.08 0 0 1-.412.79c-.074.04-.146.119-10.951 6.935ZM24 22.94A1.135 1.135 0 0 1 22.803 24h-5.634a1.061 1.061 0 1 1 .001-2.112h5.633A1.134 1.134 0 0 1 24 22.938Z" /></symbol>
  <symbol id="file-icon-prettier" viewBox="0 0 16 16" stroke="none" fill="#000" data-filenames=".prettierignore .prettierrc .prettierrc.cjs .prettierrc.cts .prettierrc.js .prettierrc.json .prettierrc.json5 .prettierrc.jsonc .prettierrc.mjs .prettierrc.mts .prettierrc.toml .prettierrc.ts .prettierrc.yaml .prettierrc.yml prettier.config.cjs prettier.config.cts prettier.config.js prettier.config.json prettier.config.json5 prettier.config.jsonc prettier.config.mjs prettier.config.mts prettier.config.toml prettier.config.ts prettier.config.yaml prettier.config.yml"><path fill="#f44336" d="M2 8h4v1H2zm0 6h4v1H2zm9-10h3v1h-3zM2 2h3v1H2z" /><path fill="#f9a825" d="M9 2h3v1H9zm1 4h4v1h-4zm-5 6h1v1H5zm-3-2h6v1H2z" /><path fill="#26a69a" d="M2 12h3v1H2zm7-4h5v1H9zM2 4h4v1H2zm3-2h4v1H5z" /><path fill="#ba68c8" d="M2 6h3v1H2zm7-2h2v1H9zm-1 6h4v1H8z" /></symbol>
  <symbol id="file-icon-proto" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="proto"><path fill="#00bfa5" d="M16 27 2 19v-5l14 8z" /><path fill="#ffeb3b" d="m30 14-14 8v5l14-8z" /><path fill="#ff5722" d="M16 6 2 14v5l14-8z" /><path fill="#00e676" d="m30 19-14-8V6l14 8z" /><path fill="#03a9f4" d="M16 27 2 19v-5l14 8z" /></symbol>
  <symbol id="file-icon-pug" viewBox="0 0 128 128" stroke="none" fill="#000" data-extensions="jade pug" data-filenames=".pug-lintrc .pug-lintrc.js .pug-lintrc.json"><g transform="translate(-.25 -1.71)"><path fill="#ffe0b2" d="M107.4 50.9c-.2-4.4.4-8.3-1.6-11.6-4.8-8.2-16.8-13-40.8-13v.7h-.5.5v-.7c-24 0-36.6 4.8-41.4 13.1-1.9 3.4-1.7 7.2-2 11.6-.2 3.5-1.8 7.2-1.1 11.2.8 5.2 1.1 10.4 1.9 15.2.6 3.9 6 7.2 6.5 10.9 1.4 10.2 12 14.9 36 14.9v.8h-.6.7v-.8c24 0 34.2-4.7 35.5-14.9.5-3.8 5.5-7 6.1-10.9.8-4.8 1.1-10 1.9-15.2.7-4-.9-7.8-1.1-11.3" /><path fill="#ffe0b2" d="M64.6 54.5c4.3.1 7.3 2.8 10.1 5.3 3.3 2.9 8.9 4.9 11.2 7.4s5.3 5 6.4 8.9 1.4 8.9 1.4 10.2.7 1 2.7 0c4.7-2.3 9.9-8.5 9.9-8.5-.6 3.9-5.7 7.4-6.2 11.1C98.9 99.1 89 104 64.5 104h-.1.6" /><path fill="#ffe0b2" d="M80.4 46.7c.9 3.1 4.1 13.6-2.1 10.1 0 0 2.6 1.5 4.2 7.2 1.7 5.7 5.8 6.4 5.8 6.4s6.7 1.3 11.7-3c4.2-3.6 4.9-10 3.1-14.9-1.8-4.8-5-6.3-9.7-7.3-4.7-1.1-14.1-2-13 1.5" /><circle cx="92.3" cy="58.1" r="8.8" /><circle cx="90" cy="54.2" r="2.3" fill="#fafafa" /><path fill="#ffe0b2" d="M78.9 57.7s7.9 5.4 12.2 10.7 4.2 6.3 4.2 6.3l-3.1 1.4s-4.4-8.3-9.8-11.4c-5.5-3.1-6.1-5.7-6.1-5.7zm-14-3.2c-4.3.1-7.5 2.8-10.4 5.3-3.3 2.9-9.1 4.9-11.4 7.4s-5.4 5-6.5 8.9-1.5 8.9-1.5 10.2.2 1.4-2.7 0c-4.7-2.2-9.9-8.5-9.9-8.5.6 3.9 5.7 7.4 6.2 11.1C30.1 99.1 40 104 64.5 104h.5" /><path fill="#4e342e" d="M88.1 71.4C83.3 65.5 75.6 60 64.9 60h-.1c-10.7 0-18.4 5.5-23.2 11.4-5 6.1-4.6 8.5-4.6 14.3 0 21 7.4 15 12.3 17.6 5 2.5 10.2 1.7 15.5 1.7h.1c5.4 0 10.5.7 15.5-1.8 4.9-2.5 12.3 3.7 12.3-17.3.1-5.8.4-8.4-4.6-14.5" /><path fill="#3e2723" d="M64.4 65.2s-.7 9.7-2.1 11.6l2.6-.6z" /><path fill="#3e2723" d="M65.1 65.2s.7 9.7 2.1 11.6l-2.6-.6z" /><path fill="#4e342e" d="M56.7 62.9c-1-2.3 2.6-6 8.3-6.1 5.7 0 9.3 3.7 8.3 6.1S68.7 66 65 66.1c-3.6-.1-7.3-.8-8.3-3.2" /><path d="M65 65.2c0-.4 3.4-.5 5.2-1.7 0 0-3.7 1.2-4.5.7-.8-.4-1-1.6-1-1.6s-.3 1.2-.9 1.6c-.7.4-4.9-.7-4.9-.7s5.6 1.4 5.6 1.7-.1 1.3-.1 2c0 2.5 0 8.7.4 9.2.6.9.4-6.7.4-9.2-.1-.8-.1-1.6-.2-2" /><path fill="#795548" d="M65.2 78.6c1.7 0 4.7 1.2 7.4 3.1-2.6-2.9-5.7-4.9-7.4-4.9-1.8 0-5.6 2.2-8.3 5.4 2.8-2.2 6.4-3.6 8.3-3.6" /><g fill="#3e2723"><path d="M64.5 96.3c-3.8 0-7.5-1.2-10.9-2.1-.7-.2-1.4.3-2.1.1-6.3-2-11.4-5.4-14.5-9.7v1c0 21 7.4 15.1 12.3 17.6 5 2.5 10.2 1.7 15.5 1.7h.1c5.4 0 10.5.7 15.5-1.8 4.9-2.5 12.3 3.6 12.3-17.4 0-.8 0-1.6.1-2.3-2.9 4.7-8.2 8.4-14.8 10.6-.6.2-2-.3-2.6-.2-3.6 1.2-6.8 2.5-10.9 2.5" /><path d="M55 85s-2.5 7.5-.8 10.8l-2.3-1s1.7-7.6 3.1-9.8m19.8 0s2.5 7.5.8 10.8l2.3-1s-1.8-7.6-3.1-9.8" /></g><path fill="#ffe0b2" d="M48.6 46.7c-.9 3.1-4.1 13.6 2.1 10.1 0 0-2.6 1.5-4.2 7.2s-5.8 6.4-5.8 6.4-6.7 1.3-11.7-3c-4.2-3.6-4.9-10-3.1-14.9s5-6.3 9.7-7.3c4.7-1.1 14-2 13 1.5" /><path d="M64.9 76.8c2.7 0 11.1 5.8 11.2 12.9v-.4c0-7.4-6.8-13.3-11.2-13.3s-11.2 6-11.2 13.3v.4c.1-7.1 8.5-12.9 11.2-12.9" /><g fill="#3e2723"><ellipse cx="66.7" cy="61.5" rx=".8" ry="1.5" transform="rotate(-14.465 66.71 61.469)" /><ellipse cx="62.4" cy="61.5" rx=".8" ry="1.5" transform="rotate(17.235 62.372 61.463)" /></g><circle cx="37.2" cy="58.1" r="8.8" /><circle cx="39.5" cy="54.2" r="2.3" fill="#fafafa" /><path fill="#795548" d="M67.5 58.2c0-.1-2.3 1-2.9 1.1-.6-.1-2.9-1.2-2.9-1.1z" /><path fill="#ffe0b2" d="M50 57.7s-7.9 5.4-12.2 10.7-4.2 6.3-4.2 6.3l3.1 1.4s4.4-8.3 9.8-11.4 6.1-5.7 6.1-5.7z" /><path fill="#ffe0b2" d="M32.7 41.7S30 49.1 24 52.2c0 0 9.4-1.1 8.7-10.5m63.1 0s2.7 7.4 8.7 10.5c0 0-9.4-1.1-8.7-10.5M78.7 55.5s-5.9-6.2-13.8-6.4h.2c-8 .2-13.8 6.4-13.8 6.4 6.9-4.8 12.8-4.7 13.8-4.7-.1 0 6.7-.1 13.6 4.7m-6.9-13s-3-4.2-7-4.3h.2c-3 .1-6.9 4.3-6.9 4.3 3.4-3.3 6.9-3.2 6.9-3.2s3.3-.1 6.8 3.2M37.2 73.2s-4.7 2.3-8.1.9H29c-3-1.7-4.5-6.8-4.5-6.8s3 9 12.7 5.9m54.8 0s4.7 2.3 8.1.9c4-1.7 4.6-6.8 4.6-6.8s-3 9-12.7 5.9" /><path fill="#ffe0b2" d="M42.6 41.2c2.6-.5 6.9-.6 10.3.5 4.3 1.5.8 7 1.7 7.3s2.1-3.8 10.1-3.4c8.1.4 9 4 10.1 3.4s-1.1-10 11-7.8c0 0-12.7-3.4-12.1 5.8 0 0-7.3-5.6-17.5-.6.1 0 2.7-8.6-13.6-5.2m44.3 0c.2 0 .3.1.4.1s-.1-.1-.4-.1M39.1 28.9S28.3 42.5 26.7 47.7c-1.6 5.3-2.8 27-4.2 30.1l-5-21.4 9.2-22.3zm50.8 0s10.8 13.6 12.4 18.8c1.6 5.3 2.8 27 4.2 30.1l5-21.4-9.2-22.3z" /><path fill="#4e342e" d="M89.4 28.9s11.6 9.7 15 20.9 2 24.8 4.6 26.5c3.7 2.4 7.9-11.9 9.3-13.4 2.2-2.4 9.5-8.5 10-9.6s-14.8-17.8-21.5-21.1c-8.1-3.8-18.1-4.1-17.4-3.3" /><path fill="#3e2723" d="M99.3 34.9s13.7 17.5 13.5 39.3l5.5-11.2c-.1 0-4.9-14.3-19-28.1" /><path fill="#4e342e" d="M39.1 28.9s-11.6 9.7-15 20.9-2 24.8-4.6 26.5c-3.7 2.4-7.9-11.9-9.3-13.4C8 60.5.7 54.4.2 53.3S15 35.5 21.7 32.2c8.1-3.8 18.1-4.1 17.4-3.3" /><path fill="#3e2723" d="M29.2 34.9S15.5 52.4 15.7 74.2L10.3 63s4.8-14.3 18.9-28.1" /><path fill="#ffe0b2" d="M21.8 74.6s1 5.4 2.6 7.1.5-1.3.5-1.3-1.7-.9-1.4-7.8-1.7 2-1.7 2m85.3 0s-1 5.4-2.6 7.1-.5-1.3-.5-1.3 1.7-.9 1.4-7.8 1.7 2 1.7 2" /><g fill="#3e2723"><circle cx="54.5" cy="70.5" r=".8" /><circle cx="49.9" cy="75.3" r=".8" /><circle cx="48.4" cy="70.5" r=".8" /></g><g fill="#3e2723"><circle cx="74" cy="70.5" r=".8" /><circle cx="78.6" cy="75.3" r=".8" /><circle cx="80.1" cy="70.5" r=".8" /></g></g></symbol>
  <symbol id="file-icon-python" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="cpy gyp gypi ipy py pyi pyt pyw rpy"><path fill="#0288d1" d="M9.86 2A2.86 2.86 0 0 0 7 4.86v1.68h4.29c.39 0 .71.57.71.96H4.86A2.86 2.86 0 0 0 2 10.36v3.781a2.86 2.86 0 0 0 2.86 2.86h1.18v-2.68a2.85 2.85 0 0 1 2.85-2.86h5.25c1.58 0 2.86-1.271 2.86-2.851V4.86A2.86 2.86 0 0 0 14.14 2zm-.72 1.61c.4 0 .72.12.72.71s-.32.891-.72.891c-.39 0-.71-.3-.71-.89s.32-.711.71-.711" /><path fill="#fdd835" d="M17.959 7v2.68a2.85 2.85 0 0 1-2.85 2.859H9.86A2.85 2.85 0 0 0 7 15.389v3.75a2.86 2.86 0 0 0 2.86 2.86h4.28A2.86 2.86 0 0 0 17 19.14v-1.68h-4.291c-.39 0-.709-.57-.709-.96h7.14A2.86 2.86 0 0 0 22 13.64V9.86A2.86 2.86 0 0 0 19.14 7zM8.32 11.513l-.004.004.038-.004zm6.54 7.276c.39 0 .71.3.71.89a.71.71 0 0 1-.71.71c-.4 0-.72-.12-.72-.71s.32-.89.72-.89" /></symbol>
  <symbol id="file-icon-python-misc" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="egg pyc whl" data-filenames=".coverage .coveragerc .pylintrc .python-version .scrapy celerybeat-schedule celerybeat.pid manifest.in pipfile py.typed pylintrc pyproject.toml requirements.txt"><path fill="#757575" d="M15 2H6a2.006 2.006 0 0 0-2 2v22a2.006 2.006 0 0 0 2 2h16a2 2 0 0 0 2-2V11Zm3 22H6v-2h12Zm0-4H6v-2h12Zm0-4H6v-2h12Zm-4-4V4l8 8Z" /><path fill="#fbc02d" d="M30.714 16H28v5h-9v7.714A1.286 1.286 0 0 0 20.286 30h6.428A1.286 1.286 0 0 0 28 28.714V26h-6v-1h8.714A1.286 1.286 0 0 0 32 23.714v-6.428A1.286 1.286 0 0 0 30.714 16M24 28h3v1h-3Z" /><path fill="#0288d1" d="M25.714 12h-6.428A1.286 1.286 0 0 0 18 13.286V16h6v1h-8.714A1.286 1.286 0 0 0 14 18.286v6.428A1.286 1.286 0 0 0 15.286 26H18v-6h9v-6.714A1.286 1.286 0 0 0 25.714 12M22 14h-3v-1h3Z" /></symbol>
  <symbol id="file-icon-r" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="r rhistory rmd rprofile rt" data-filenames=".rhistory"><path fill="#1976d2" d="M11.956 4.05c-5.694 0-10.354 3.106-10.354 6.947 0 3.396 3.686 6.212 8.531 6.813v2.205h3.53V17.82c.88-.093 1.699-.259 2.475-.497l1.43 2.692h3.996l-2.402-4.048c1.936-1.263 3.147-3.034 3.147-4.97 0-3.841-4.659-6.947-10.354-6.947m1.584 2.712c4.349 0 7.558 1.45 7.558 4.753 0 1.77-.952 3.013-2.505 3.779a1 1 0 0 1-.228-.156c-.373-.165-.994-.352-.994-.352s3.085-.227 3.085-3.302-3.23-3.127-3.23-3.127h-7.092v7.413c-2.64-.766-4.462-2.392-4.462-4.255 0-2.63 3.52-4.753 7.868-4.753m.156 4.12h2.143s.983-.05.983.974c0 1.004-.983 1.004-.983 1.004h-2.143v-1.977m-.031 4.566h.952c.186 0 .28.052.445.207.135.103.28.3.404.476-.57.073-1.17.104-1.801.104z" /></symbol>
  <symbol id="file-icon-razor" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="cshtml razor vbhtml"><path fill="#42a5f5" d="M12 15c.81 0 1.5-.3 2.11-.89.59-.61.89-1.3.89-2.11s-.3-1.5-.89-2.11C13.5 9.3 12.81 9 12 9s-1.5.3-2.11.89C9.3 10.5 9 11.19 9 12s.3 1.5.89 2.11c.61.59 1.3.89 2.11.89m0-13c2.75 0 5.1 1 7.05 2.95S22 9.25 22 12v1.45c0 1-.35 1.85-1 2.55-.7.67-1.5 1-2.5 1-1.2 0-2.19-.5-2.94-1.5-1 1-2.18 1.5-3.56 1.5-1.37 0-2.55-.5-3.54-1.46C7.5 14.55 7 13.38 7 12c0-1.37.5-2.55 1.46-3.54C9.45 7.5 10.63 7 12 7c1.38 0 2.55.5 3.54 1.46C16.5 9.45 17 10.63 17 12v1.45c0 .41.16.77.46 1.08s.65.47 1.04.47c.42 0 .77-.16 1.07-.47s.43-.67.43-1.08V12c0-2.19-.77-4.07-2.35-5.65S14.19 4 12 4s-4.07.77-5.65 2.35S4 9.81 4 12s.77 4.07 2.35 5.65S9.81 20 12 20h5v2h-5c-2.75 0-5.1-1-7.05-2.95S2 14.75 2 12s1-5.1 2.95-7.05S9.25 2 12 2" /></symbol>
  <symbol id="file-icon-react" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="jsx"><path fill="#00bcd4" d="M16 12c7.444 0 12 2.59 12 4s-4.556 4-12 4-12-2.59-12-4 4.556-4 12-4m0-2c-7.732 0-14 2.686-14 6s6.268 6 14 6 14-2.686 14-6-6.268-6-14-6" /><path fill="#00bcd4" d="M16 14a2 2 0 1 0 2 2 2 2 0 0 0-2-2" /><path fill="#00bcd4" d="M10.458 5.507c2.017 0 5.937 3.177 9.006 8.493 3.722 6.447 3.757 11.687 2.536 12.392a.9.9 0 0 1-.457.1c-2.017 0-5.938-3.176-9.007-8.492C8.814 11.553 8.779 6.313 10 5.608a.9.9 0 0 1 .458-.1m-.001-2A2.87 2.87 0 0 0 9 3.875C6.13 5.532 6.938 12.304 10.804 19c3.284 5.69 7.72 9.493 10.74 9.493A2.87 2.87 0 0 0 23 28.124c2.87-1.656 2.062-8.428-1.804-15.124-3.284-5.69-7.72-9.493-10.74-9.493Z" /><path fill="#00bcd4" d="M21.543 5.507a.9.9 0 0 1 .457.1c1.221.706 1.186 5.946-2.536 12.393-3.07 5.316-6.99 8.493-9.007 8.493a.9.9 0 0 1-.457-.1C8.779 25.686 8.814 20.446 12.536 14c3.07-5.316 6.99-8.493 9.007-8.493m0-2c-3.02 0-7.455 3.804-10.74 9.493C6.939 19.696 6.13 26.468 9 28.124a2.87 2.87 0 0 0 1.457.369c3.02 0 7.455-3.804 10.74-9.493C25.061 12.304 25.87 5.532 23 3.876a2.87 2.87 0 0 0-1.457-.369" /></symbol>
  <symbol id="file-icon-react_ts" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="tsx"><path fill="#0288d1" d="M16 12c7.444 0 12 2.59 12 4s-4.556 4-12 4-12-2.59-12-4 4.556-4 12-4m0-2c-7.732 0-14 2.686-14 6s6.268 6 14 6 14-2.686 14-6-6.268-6-14-6" /><path fill="#0288d1" d="M16 14a2 2 0 1 0 2 2 2 2 0 0 0-2-2" /><path fill="#0288d1" d="M10.458 5.507c2.017 0 5.937 3.177 9.006 8.493 3.722 6.447 3.757 11.687 2.536 12.392a.9.9 0 0 1-.457.1c-2.017 0-5.938-3.176-9.007-8.492C8.814 11.553 8.779 6.313 10 5.608a.9.9 0 0 1 .458-.1m-.001-2A2.87 2.87 0 0 0 9 3.875C6.13 5.532 6.938 12.304 10.804 19c3.284 5.69 7.72 9.493 10.74 9.493A2.87 2.87 0 0 0 23 28.124c2.87-1.656 2.062-8.428-1.804-15.124-3.284-5.69-7.72-9.493-10.74-9.493Z" /><path fill="#0288d1" d="M21.543 5.507a.9.9 0 0 1 .457.1c1.221.706 1.186 5.946-2.536 12.393-3.07 5.316-6.99 8.493-9.007 8.493a.9.9 0 0 1-.457-.1C8.779 25.686 8.814 20.446 12.536 14c3.07-5.316 6.99-8.493 9.007-8.493m0-2c-3.02 0-7.455 3.804-10.74 9.493C6.939 19.696 6.13 26.468 9 28.124a2.87 2.87 0 0 0 1.457.369c3.02 0 7.455-3.804 10.74-9.493C25.061 12.304 25.87 5.532 23 3.876a2.87 2.87 0 0 0-1.457-.369" /></symbol>
  <symbol id="file-icon-readme" viewBox="0 0 16 16" stroke="none" fill="none" data-filenames="readme readme.md readme.rst readme.txt"><path d="M0 0h24v24H0z" /><path fill="#42a5f5" d="M8 1C4.136 1 1 4.136 1 8s3.136 7 7 7 7-3.136 7-7-3.136-7-7-7m1 11H7V7.5h2zm0-6H7V4h2z" /></symbol>
  <symbol id="file-icon-ruby" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="erb gemspec podspec rake rb rbi rbs rbx rjs ru" data-filenames=".ruby-version appraisals berksfile berksfile.lock brewfile capfile cheffile dangerfile deliverfile guardfile gymfile hobofile matchfile podfile puppetfile rakefile rantfile scanfile snapfile thorfile"><path fill="#f44336" d="M18.041 3.177c2.24.382 2.879 1.919 2.843 3.527V6.67l-1.013 13.266-13.132.897h.008c-1.093-.044-3.518-.151-3.634-3.545l1.217-2.222 2.462 5.74 2.097-6.77-.045.009.018-.018 6.85 2.186L13.945 9.3l6.53-.409-5.144-4.212 2.71-1.51v.009M3.113 17.252v.017zM6.916 6.874c2.63-2.622 6.033-4.168 7.34-2.844 1.297 1.306-.072 4.523-2.702 7.135-2.666 2.613-6.015 4.248-7.322 2.933-1.306-1.324.036-4.612 2.675-7.224z" /></symbol>
  <symbol id="file-icon-rust" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="ron rs" data-filenames="cargo.toml"><path fill="#ff7043" d="m30 12-4-2V6h-4l-2-4-4 2-4-2-2 4H6v4l-4 2 2 4-2 4 4 2v4h4l2 4 4-2 4 2 2-4h4v-4l4-2-2-4ZM6 16a9.9 9.9 0 0 1 .842-4H10v8H6.842A9.9 9.9 0 0 1 6 16m10 10a9.98 9.98 0 0 1-7.978-4H16v-2h-2v-2h4c.819.819.297 2.308 1.179 3.37a1.89 1.89 0 0 0 1.46.63h3.34A9.98 9.98 0 0 1 16 26m-2-12v-2h4a1 1 0 0 1 0 2Zm11.158 6H24a2.006 2.006 0 0 1-2-2 2 2 0 0 0-2-2 3 3 0 0 0 3-3q0-.08-.004-.161A3.115 3.115 0 0 0 19.83 10H8.022a9.986 9.986 0 0 1 17.136 10" /></symbol>
  <symbol id="file-icon-sass" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="sass scss"><path fill="#ec407a" d="M27.837 5.673a4.33 4.33 0 0 0-2.293-2.701c-2.362-1.261-6.11-1.298-9.548-.092a26.3 26.3 0 0 0-8.76 4.966c-2.752 2.542-3.438 4.925-3.189 6.194.523 2.668 3.274 4.539 5.485 6.042.418.284.822.559 1.175.816-1.429.76-4.261 2.444-5.088 4.248a3.88 3.88 0 0 0-.118 3.332A2.37 2.37 0 0 0 6.869 29.8a5.6 5.6 0 0 0 1.49.2 6.35 6.35 0 0 0 5.19-2.856 6.74 6.74 0 0 0 .864-5.382 7.3 7.3 0 0 1 2.044-.03 3.92 3.92 0 0 1 2.816 1.311 1.82 1.82 0 0 1 .423 1.262 1.55 1.55 0 0 1-.772 1.05c-.234.14-.586.355-.504.803.036.194.198.633.894.512a2.93 2.93 0 0 0 2.145-2.651 4 4 0 0 0-1.197-2.904 5.94 5.94 0 0 0-4.396-1.626 10.6 10.6 0 0 0-2.672.304 20 20 0 0 0-2.203-1.846c-1.712-1.3-3.33-2.529-3.235-4.26.125-2.263 2.468-4.532 6.964-6.744 4.016-1.976 7.254-2.037 8.944-1.438a2 2 0 0 1 1.204.883 2.77 2.77 0 0 1-.36 2.47 9.71 9.71 0 0 1-7.425 4.304 3.86 3.86 0 0 1-3.238-.757c-.278-.302-.593-.645-1.074-.383q-.565.31-.225 1.189a3.9 3.9 0 0 0 2.407 1.92 11.7 11.7 0 0 0 7.128-.671c3.527-1.35 6.681-5.202 5.756-8.787M11.895 24.475a4 4 0 0 1-.192.468 4.5 4.5 0 0 1-.753 1.081 2.83 2.83 0 0 1-2.533 1.107c-.056-.032-.078-.146-.085-.193a3.28 3.28 0 0 1 1.076-2.284 11.3 11.3 0 0 1 2.644-1.933 3.85 3.85 0 0 1-.157 1.754" /></symbol>
  <symbol id="file-icon-scala" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="sc scala"><path fill="#f44336" d="m6.457 9.894 12.523 5.163-.456 1.211L6 11.105Zm7.02-3.091L26 11.966l-.457 1.21L13.02 8.015ZM6.465 18.885l12.524 5.163-.457 1.21L6.01 20.097Zm7.007-3.086 12.524 5.163-.456 1.21-12.524-5.162Z" /><path fill="#f44336" d="M6 24.07V30l19.997-3.106V20.96zM6 5.11v5.99l20-3.11V2zm0 9.96v5.03l20-3.11v-5.03z" /></symbol>
  <symbol id="file-icon-scheme" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="scm ss"><path fill="#f44336" d="M5.11 21.186 9.887 7.303 8.945 5.11H7.407V2.813h2.296c.483 0 .896.299 1.068.724l6.58 15.353h1.539v2.296h-2.297a1.14 1.14 0 0 1-1.068-.735L11.231 10.45 7.544 21.186z" /></symbol>
  <symbol id="file-icon-settings" viewBox="0 0 24 24" stroke="none" fill="none" data-extensions="cfg cnf conf config directory dlc ini mak npmrc option prefs prop properties props repo settings sln.dotsettings sln.dotsettings.user tool-versions" data-filenames=".buildignore .clang-format .clang-format-ignore .clang-tidy .conf .jshintignore .mrconfig .yardopts compile_flags.txt manifest.mf"><path d="M0 0h24v24H0z" /><path fill="#42a5f5" d="M19.43 12.98c.04-.32.07-.64.07-.98s-.03-.66-.07-.98l2.11-1.65c.19-.15.24-.42.12-.64l-2-3.46a.5.5 0 0 0-.61-.22l-2.49 1c-.52-.4-1.08-.73-1.69-.98l-.38-2.65A.49.49 0 0 0 14 2h-4c-.25 0-.46.18-.49.42l-.38 2.65c-.61.25-1.17.59-1.69.98l-2.49-1a.6.6 0 0 0-.18-.03c-.17 0-.34.09-.43.25l-2 3.46c-.13.22-.07.49.12.64l2.11 1.65c-.04.32-.07.65-.07.98s.03.66.07.98l-2.11 1.65c-.19.15-.24.42-.12.64l2 3.46a.5.5 0 0 0 .61.22l2.49-1c.52.4 1.08.73 1.69.98l.38 2.65c.03.24.24.42.49.42h4c.25 0 .46-.18.49-.42l.38-2.65c.61-.25 1.17-.59 1.69-.98l2.49 1q.09.03.18.03c.17 0 .34-.09.43-.25l2-3.46c.12-.22.07-.49-.12-.64zm-1.98-1.71c.04.31.05.52.05.73s-.02.43-.05.73l-.14 1.13.89.7 1.08.84-.7 1.21-1.27-.51-1.04-.42-.9.68c-.43.32-.84.56-1.25.73l-1.06.43-.16 1.13-.2 1.35h-1.4l-.19-1.35-.16-1.13-1.06-.43c-.43-.18-.83-.41-1.23-.71l-.91-.7-1.06.43-1.27.51-.7-1.21 1.08-.84.89-.7-.14-1.13c-.03-.31-.05-.54-.05-.74s.02-.43.05-.73l.14-1.13-.89-.7-1.08-.84.7-1.21 1.27.51 1.04.42.9-.68c.43-.32.84-.56 1.25-.73l1.06-.43.16-1.13.2-1.35h1.39l.19 1.35.16 1.13 1.06.43c.43.18.83.41 1.23.71l.91.7 1.06-.43 1.27-.51.7 1.21-1.07.85-.89.7zM12 8c-2.21 0-4 1.79-4 4s1.79 4 4 4 4-1.79 4-4-1.79-4-4-4m0 6c-1.1 0-2-.9-2-2s.9-2 2-2 2 .9 2 2-.9 2-2 2" /></symbol>
  <symbol id="file-icon-shader" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="cginc comp comp.glsl comp.hlsl compute compute.glsl compute.hlsl computeshader frag frag.glsl fragment.glsl fragmentshader fs.glsl fx fxh geom geom.glsl geom.hlsl geometry.glsl geometry.hlsl geometryshader glsl gs.glsl hlsl hlsli pixel.hlsl psh px.hlsl rahit rahit.glsl rcall rcall.glsl rchit rchit.glsl rgen rgen.glsl rint rint.glsl rmiss rmiss.glsl shader slang spv tesc tesc.glsl tese tese.glsl tess.hlsl tessellation.hlsl ts.glsl vert vert.glsl vertex.glsl vertexshader vs.glsl vsh wgsl"><path fill="#ab47bc" d="M10.469 17.102a4.083 4.083 0 1 1-8.166 0 4.083 4.083 0 0 1 8.166 0m5.069-9.666a4.083 4.083 0 1 0-5.446 3.296c3.13 1.231 3.867 2.474 3.475 5.828a4.083 4.083 0 1 0 5.446-3.295c-3.13-1.232-3.869-2.475-3.475-5.829" /></symbol>
  <symbol id="file-icon-solidity" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="sol"><g fill="#0288d1"><path d="m5.747 14.046 6.254 8.61 6.252-8.61-6.254 3.807z" /><path d="M11.999 1.343 5.747 11.83l6.252 3.807 6.253-3.807z" /></g></symbol>
  <symbol id="file-icon-svelte" viewBox="0 0 300 300" stroke="none" fill="#000" data-extensions="svelte" data-filenames="svelte.config.cjs svelte.config.cts svelte.config.js svelte.config.mjs svelte.config.mts svelte.config.ts"><path fill="#ff5722" d="M175.94 24.328c-13.037.252-26.009 3.872-37.471 11.174L79.912 72.818a67.13 67.13 0 0 0-30.355 44.906 70.8 70.8 0 0 0 6.959 45.445 67.2 67.2 0 0 0-10.035 25.102 71.54 71.54 0 0 0 12.236 54.156c23.351 33.41 69.468 43.311 102.81 22.07l58.559-37.158a67.36 67.36 0 0 0 30.355-44.906 70.77 70.77 0 0 0-6.982-45.422 67.65 67.65 0 0 0 10.059-25.102 71.63 71.63 0 0 0-12.236-54.156v-.18c-15.324-21.925-40.453-33.727-65.342-33.246zm5.137 28.68a46.5 46.5 0 0 1 36.09 19.969 42.98 42.98 0 0 1 7.365 32.557 45 45 0 0 1-1.393 5.455l-1.123 3.37-2.986-2.247a75.9 75.9 0 0 0-22.902-11.45l-2.244-.651.201-2.246a13.16 13.16 0 0 0-2.379-8.711 13.99 13.99 0 0 0-14.953-5.412 12.8 12.8 0 0 0-3.594 1.572l-58.578 37.25a12.24 12.24 0 0 0-5.502 8.15 13.1 13.1 0 0 0 2.246 9.834 14.03 14.03 0 0 0 14.93 5.569 13.5 13.5 0 0 0 3.594-1.573l22.453-14.234a41.8 41.8 0 0 1 11.898-5.232 46.48 46.48 0 0 1 49.914 18.502 43.02 43.02 0 0 1 7.363 32.557 40.42 40.42 0 0 1-18.254 27.078l-58.58 37.316a43 43 0 0 1-11.898 5.23A46.545 46.545 0 0 1 82.81 227.14a42.98 42.98 0 0 1-7.341-32.557 38 38 0 0 1 1.39-5.41l1.102-3.37 3.008 2.246a75.9 75.9 0 0 0 22.836 11.361l2.244.65-.201 2.247a13.25 13.25 0 0 0 2.447 8.644 14.03 14.03 0 0 0 15.043 5.569 13.1 13.1 0 0 0 3.592-1.573l58.467-37.316a12.17 12.17 0 0 0 5.502-8.173 12.96 12.96 0 0 0-2.246-9.811 14.03 14.03 0 0 0-15.043-5.568 12.8 12.8 0 0 0-3.592 1.57l-22.453 14.258a42.9 42.9 0 0 1-11.877 5.209 46.52 46.52 0 0 1-49.846-18.5 43.02 43.02 0 0 1-7.297-32.557A40.42 40.42 0 0 1 96.798 96.98l58.646-37.316a42.8 42.8 0 0 1 11.811-5.21 46.5 46.5 0 0 1 13.822-1.444z" /></symbol>
  <symbol id="file-icon-svg" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="svg"><path fill="#ffb300" d="M29.168 14.03a2.7 2.7 0 0 0-1.968-.83 2.51 2.51 0 0 0-1.929.8h-4.443l3.078-3.078a2.835 2.835 0 0 0 2.857-2.842 2.6 2.6 0 0 0-.831-1.969 2.82 2.82 0 0 0-2.014-.788 2.67 2.67 0 0 0-1.968.788 2.36 2.36 0 0 0-.812 1.922L18 11.17V6.726a2.51 2.51 0 0 0 .8-1.929 2.7 2.7 0 0 0-.832-1.968 2.745 2.745 0 0 0-3.936 0 2.7 2.7 0 0 0-.832 1.968 2.51 2.51 0 0 0 .8 1.93v4.443l-3.138-3.138a2.36 2.36 0 0 0-.812-1.922 2.66 2.66 0 0 0-1.968-.788 2.83 2.83 0 0 0-2.014.788 2.6 2.6 0 0 0-.831 1.969 2.74 2.74 0 0 0 .831 2.013 2.8 2.8 0 0 0 2.026.829l3.078 3.078H6.729a2.51 2.51 0 0 0-1.929-.8 2.7 2.7 0 0 0-1.968.831 2.745 2.745 0 0 0 0 3.937 2.7 2.7 0 0 0 1.968.832 2.51 2.51 0 0 0 1.929-.8h4.443l-3.078 3.077a2.835 2.835 0 0 0-2.857 2.842 2.6 2.6 0 0 0 .831 1.969 2.82 2.82 0 0 0 2.014.788 2.67 2.67 0 0 0 1.968-.788 2.36 2.36 0 0 0 .812-1.922L14 20.827v4.444a2.51 2.51 0 0 0-.8 1.929 2.784 2.784 0 0 0 4.768 1.968A2.7 2.7 0 0 0 18.8 27.2a2.51 2.51 0 0 0-.8-1.929v-4.444l3.138 3.138a2.36 2.36 0 0 0 .812 1.922 2.66 2.66 0 0 0 1.968.788 2.83 2.83 0 0 0 2.014-.788 2.6 2.6 0 0 0 .831-1.969 2.74 2.74 0 0 0-.831-2.013 2.8 2.8 0 0 0-2.026-.829L20.828 18h4.443a2.51 2.51 0 0 0 1.93.8 2.784 2.784 0 0 0 1.967-4.769Z" /></symbol>
  <symbol id="file-icon-swift" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="swift swiftdeps swiftdoc swiftmodule swiftsourceinfo xcplayground" data-filenames=".swift-format .swift-version .swiftformat .xcode-version"><path fill="#ff6e40" d="M17.087 19.721c-2.36 1.36-5.59 1.5-8.86.1a13.8 13.8 0 0 1-6.23-5.32c.67.55 1.46 1 2.3 1.4 3.37 1.57 6.73 1.46 9.1 0-3.37-2.59-6.24-5.96-8.37-8.71-.45-.45-.78-1.01-1.12-1.51 8.28 6.05 7.92 7.59 2.41-1.01 4.89 4.94 9.43 7.74 9.43 7.74.16.09.25.16.36.22.1-.25.19-.51.26-.78.79-2.85-.11-6.12-2.08-8.81 4.55 2.75 7.25 7.91 6.12 12.24-.03.11-.06.22-.05.39 2.24 2.83 1.64 5.78 1.35 5.22-1.21-2.39-3.48-1.65-4.62-1.17" /></symbol>
  <symbol id="file-icon-table" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="csv ods psv tsv xls xlsm xlsx"><path fill="#8bc34a" d="M6 2h8l6 6v12a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2m7 1.5V9h5.5zm4 7.5h-4v2h1l-2 1.67L10 13h1v-2H7v2h1l3 2.5L8 18H7v2h4v-2h-1l2-1.67L14 18h-1v2h4v-2h-1l-3-2.5 3-2.5h1z" /></symbol>
  <symbol id="file-icon-tailwindcss" viewBox="0 0 32 32" stroke="none" fill="#000" data-filenames="tailwind.config.cjs tailwind.config.cts tailwind.config.js tailwind.config.mjs tailwind.config.mts tailwind.config.ts tailwind.js tailwind.ts"><path fill="#4db6ac" d="M23.5 12H8c.89-2.3 4.02-4 7.75-4s6.86 1.7 7.75 4M14 12h15.5c-.89 2.3-4.02 4-7.75 4s-6.86-1.7-7.75-4m3.5 8H2c.89-2.3 4.02-4 7.75-4s6.86 1.7 7.75 4M8 20h15.5c-.89 2.3-4.02 4-7.75 4S8.89 22.3 8 20" /></symbol>
  <symbol id="file-icon-terraform" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="terraformignore tf tf.json tfbackend tfstate tfvars"><path fill="#5c6bc0" d="m2 10 8 4V6L2 2zm10 5 8 4v-8l-8-4zm0 11 8 4v-8l-8-4zm10-14v8l8-4V8z" /></symbol>
  <symbol id="file-icon-test-js" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="cjs.snap cy.js e2e-spec.cjs e2e-spec.js e2e-spec.mjs js.snap mjs.snap spec.cjs spec.js spec.mjs test.cjs test.js test.mjs"><path fill="#ffca28" d="M20 4v2h-2v4.531l.264.461 7.473 13.078a2 2 0 0 1 .263.992V26a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2v-.938a2 2 0 0 1 .264-.992l7.473-13.078.263-.46V6h-2V4zm0-2h-8a2 2 0 0 0-2 2v2a2 2 0 0 0 2 2v2L4.527 23.078A4 4 0 0 0 4 25.062V26a4 4 0 0 0 4 4h16a4 4 0 0 0 4-4v-.938a4 4 0 0 0-.527-1.984L20 10V8a2 2 0 0 0 2-2V4a2 2 0 0 0-2-2" /><circle cx="17" cy="17" r="1" fill="#ffca28" /><path fill="#ffca28" d="M19.72 20.715a1 1 0 0 0-1.134-.318 5 5 0 0 1-1.18.262 3.95 3.95 0 0 1-1.862-.292 2.74 2.74 0 0 0-3.371.489 2 2 0 0 0-.237.35L10 24h12Z" /></symbol>
  <symbol id="file-icon-test-jsx" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="cy.jsx cy.tsx jsx.snap spec-d.tsx spec.jsx spec.tsx test-d.tsx test.jsx test.tsx tsx.snap"><path fill="#00bcd4" d="M20 4v2h-2v4.531l.264.461 7.473 13.078a2 2 0 0 1 .263.992V26a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2v-.938a2 2 0 0 1 .264-.992l7.473-13.078.263-.46V6h-2V4zm0-2h-8a2 2 0 0 0-2 2v2a2 2 0 0 0 2 2v2L4.527 23.078A4 4 0 0 0 4 25.062V26a4 4 0 0 0 4 4h16a4 4 0 0 0 4-4v-.938a4 4 0 0 0-.527-1.984L20 10V8a2 2 0 0 0 2-2V4a2 2 0 0 0-2-2" /><circle cx="17" cy="17" r="1" fill="#00bcd4" /><path fill="#00bcd4" d="M19.72 20.715a1 1 0 0 0-1.134-.318 5 5 0 0 1-1.18.262 3.95 3.95 0 0 1-1.862-.292 2.74 2.74 0 0 0-3.371.489 2 2 0 0 0-.237.35L10 24h12Z" /></symbol>
  <symbol id="file-icon-test-ts" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="cts.snap cy.ts e2e-spec.cts e2e-spec.mts e2e-spec.ts mts.snap spec-d.ts spec.cts spec.mts spec.ts test-d.ts test.cts test.mts test.ts ts.snap"><path fill="#0288d1" d="M20 4v2h-2v4.531l.264.461 7.473 13.078a2 2 0 0 1 .263.992V26a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2v-.938a2 2 0 0 1 .264-.992l7.473-13.078.263-.46V6h-2V4zm0-2h-8a2 2 0 0 0-2 2v2a2 2 0 0 0 2 2v2L4.527 23.078A4 4 0 0 0 4 25.062V26a4 4 0 0 0 4 4h16a4 4 0 0 0 4-4v-.938a4 4 0 0 0-.527-1.984L20 10V8a2 2 0 0 0 2-2V4a2 2 0 0 0-2-2" /><circle cx="17" cy="17" r="1" fill="#0288d1" /><path fill="#0288d1" d="M19.72 20.715a1 1 0 0 0-1.134-.318 5 5 0 0 1-1.18.262 3.95 3.95 0 0 1-1.862-.292 2.74 2.74 0 0 0-3.371.489 2 2 0 0 0-.237.35L10 24h12Z" /></symbol>
  <symbol id="file-icon-tex" viewBox="0 0 1024 1024" stroke="none" fill="#000" data-extensions="aux clo cls latex ltx synctex synctex.gz tex tikz"><path fill="#2196f3" d="M80 192 64 320h32c16-80 16-96 63.242-96H176c8.837 0 16 7.163 16 16v352c0 8.837 0 16-32 16h-32v32h192v-32h-32c-32 0-32-7.163-32-16V240c0-8.837 7.163-16 16-16h16c48 0 48 16 64 96h32l-16-128zm560 0v32c16 0 45.713 0 52.57 16L776 434.666 708.57 592c-6.857 16-52.57 16-68.57 16v32h128v-32s-34.285 0-27.428-16L792 472l51.428 120c3.103 7.24-1.52 16-11.428 16v32h128v-32c-16 0-45.713 0-52.57-16L824 397.334 891.43 240c6.857-16 52.57-16 68.57-16v-32H832v32s34.285 0 27.428 16L808 360l-51.428-120c-3.103-7.24 1.52-16 11.428-16v-32zM320 384v32h32c32 0 32 7.163 32 16v352c0 8.837 0 16-32 16h-32v32h304l16-128h-32c-16 80-16 96-64 96h-64c-32 0-32-7.163-32-16V624h80c8.837 0 16 0 16 32v16h32V544h-32v16c0 32-7.163 32-16 32h-80V432c0-8.837 0-16 32-16h64c48 0 48 16 64 96h32l-16-128z" /></symbol>
  <symbol id="file-icon-toml" viewBox="0 0 16 16" stroke="none" fill="#000" data-extensions="toml tosd"><path fill="#455a64" d="M4 6V4h8v2H9v7H7V6z" /><path fill="#ef5350" d="M4 1v1H2v12h2v1H1V1zm8 0v1h2v12h-2v1h3V1z" /></symbol>
  <symbol id="file-icon-tsconfig" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="tsconfig.json" data-filenames="tsconfig.app.json tsconfig.base.json tsconfig.build.json tsconfig.cjs.json tsconfig.client.json tsconfig.config.json tsconfig.declaration.json tsconfig.dev.json tsconfig.doc.json tsconfig.e2e.json tsconfig.editor.json tsconfig.eslint.json tsconfig.esm.json tsconfig.json tsconfig.lib.json tsconfig.lib.prod.json tsconfig.main.json tsconfig.mjs.json tsconfig.node.json tsconfig.paths.json tsconfig.prod.json tsconfig.renderer.json tsconfig.server.json tsconfig.spec.json tsconfig.test.json tsconfig.vitest.json tsconfig.web.json tsconfig.webworker.json tsconfig.worker.json"><path fill="#757575" d="M15 2H6a2.006 2.006 0 0 0-2 2v22a2.006 2.006 0 0 0 2 2h6v-4H6v-2h6v-2H6v-2h6v-2H6v-2h6v-2h2V4l8 8h2v-1Z" /><path fill="#0288d1" d="M12 12v18h18V12Zm8 6h-2v8h-2v-8h-2v-2h6Zm8 0h-4v2h2a2.006 2.006 0 0 1 2 2v2a2.006 2.006 0 0 1-2 2h-4v-2h4v-2h-2a2.006 2.006 0 0 1-2-2v-2a2.006 2.006 0 0 1 2-2h4Z" /></symbol>
  <symbol id="file-icon-tune" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="env" data-filenames=".dev.vars .env.alpha .env.defaults .env.dev .env.dev.local .env.development .env.development.local .env.dist .env.e2e .env.example .env.local .env.preprod .env.preview .env.prod .env.prod.example .env.prod.local .env.production .env.production.example .env.production.local .env.qa .env.qa.local .env.sample .env.schema .env.stage .env.staging .env.staging.local .env.stg .env.stg.local .env.template .env.test .env.test.example .env.test.local .env.testing .env.uat .vars"><path fill="#fbc02d" d="M12 10h10v2H12z" /><path fill="#fbc02d" d="M16 4h2v8h-2zm4 18h10v2H20zm4 2h2v4h-2zm0-20h2v14h-2zM2 18h10v2H2z" /><path fill="#fbc02d" d="M6 18h2v10H6zM6 4h2v10H6zm10 12h2v12h-2z" /></symbol>
  <symbol id="file-icon-typescript" viewBox="0 0 16 16" stroke="none" fill="#000" data-extensions="cts mts ts"><path fill="#0288d1" d="M2 2v12h12V2zm4 6h3v1H8v4H7V9H6zm5 0h2v1h-2v1h1a1.003 1.003 0 0 1 1 1v1a1.003 1.003 0 0 1-1 1h-2v-1h2v-1h-1a1.003 1.003 0 0 1-1-1V9a1.003 1.003 0 0 1 1-1" /></symbol>
  <symbol id="file-icon-typescript-def" viewBox="0 0 16 16" stroke="none" fill="#000" data-extensions="d.cts d.ets d.mts d.ts"><g fill="#0288d1"><path d="M2 2v12h12V2zm1 1h10v10H3z" /><path d="M5 7v1h1v4h1V8h1V7zm5 0a1.003 1.003 0 0 0-1 1v1a1.003 1.003 0 0 0 1 1h1v1H9v1h2a1.003 1.003 0 0 0 1-1v-1a1.003 1.003 0 0 0-1-1h-1V8h2V7z" /></g></symbol>
  <symbol id="file-icon-unity" viewBox="0 0 16 16" stroke="none" fill="#000" data-extensions="unity unitypackage"><path fill="#42a5f5" d="M8 6.5 5 5l2-1V2L2 5v5l2-1V6.5L7 8v4.5L4 11l-2 1 6 3 6-3-2-1-3 1.5V8l3-1.5V9l2 1V5L9 2v2l2 1Z" /></symbol>
  <symbol id="file-icon-video" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="avi flv gifv m2v m4v mkv mov mp2 mp4 mpe mpeg mpg mpv ogv qt rm rmvb vob webm wmv yuv"><path fill="#ff9800" d="m24 6 2 6h-4l-2-6h-3l2 6h-4l-2-6h-3l2 6H8L6 6H5a3 3 0 0 0-3 3v14a3 3 0 0 0 3 3h22a3 3 0 0 0 3-3V6Z" /></symbol>
  <symbol id="file-icon-vim" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="exrc gvimrc vim viminfo vimrc"><path fill="#43a047" d="M22.19 4H16v4h2.19L12 14.19V8h2V4H2v4h2v20h4v-.01l.01.01L28 8V4z" /></symbol>
  <symbol id="file-icon-vite" viewBox="0 0 32 32" stroke="none" fill="#000" data-filenames="vite.config.cjs vite.config.cts vite.config.js vite.config.mjs vite.config.mts vite.config.ts"><path fill="#a0f" d="M29.313 12h-6.664a1.427 1.427 0 0 1-1.1-2.24l4.398-6.676A.703.703 0 0 0 25.397 2H8.428a.62.62 0 0 0-.55.289l-5.77 8.627A.703.703 0 0 0 2.658 12h8.175a1.427 1.427 0 0 1 1.099 2.24l-4.48 6.676A.702.702 0 0 0 8 22l6.695.002A1.34 1.34 0 0 1 16 23.375v5.934a.652.652 0 0 0 1.168.433l12.694-16.586a.725.725 0 0 0-.55-1.156" /></symbol>
  <symbol id="file-icon-vitest" viewBox="0 0 32 32" stroke="none" fill="#000" data-filenames="vitest.config.cjs vitest.config.cts vitest.config.js vitest.config.mjs vitest.config.mts vitest.config.ts vitest.e2e.config.cjs vitest.e2e.config.cts vitest.e2e.config.js vitest.e2e.config.mjs vitest.e2e.config.mts vitest.e2e.config.ts vitest.unit.config.cjs vitest.unit.config.cts vitest.unit.config.js vitest.unit.config.mjs vitest.unit.config.mts vitest.unit.config.ts vitest.workspace.cjs vitest.workspace.cts vitest.workspace.js vitest.workspace.mjs vitest.workspace.mts vitest.workspace.ts"><path fill="#00e676" d="M15.438 29.636a.685.685 0 0 1-1.029.213L2.274 20.755A.65.65 0 0 1 2 20.187V9.175a.715.715 0 0 1 1.166-.568l7.404 5.612a1.47 1.47 0 0 0 2.125-.497l6.102-11.367A.72.72 0 0 1 19.414 2h9.872a.76.76 0 0 1 .617 1.137l-14.465 26.57Z" /></symbol>
  <symbol id="file-icon-vscode" viewBox="0 0 16 16" stroke="none" fill="#000" data-extensions="code-profile code-snippets code-workplace code-workspace vscodeignore vsix vsixmanifest"><path fill="#2196f3" d="M11.5 11.19V4.8L7.3 7.99M1.17 6.07a.6.6 0 0 1-.01-.81L2 4.48c.14-.13.48-.18.73 0l2.39 1.83 5.55-5.09c.22-.22.61-.32 1.05-.08l2.8 1.34c.25.15.49.38.49.81v9.49c0 .28-.2.58-.42.7l-3.08 1.48c-.22.09-.64 0-.79-.14L5.11 9.69l-2.38 1.83c-.27.18-.6.13-.74 0l-.84-.77c-.22-.23-.2-.61.04-.84l2.1-1.9" /></symbol>
  <symbol id="file-icon-vue" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="vue"><path fill="#41b883" d="M1.791 3.851 12 21.471 22.209 3.936V3.85H18.24l-6.18 10.616L5.906 3.851z" /><path fill="#35495e" d="m5.907 3.851 6.152 10.617L18.24 3.851h-3.723L12.084 8.03 9.66 3.85z" /></symbol>
  <symbol id="file-icon-vue-config" viewBox="0 0 32 32" stroke="none" fill="#000" data-filenames=".vuerc vetur.config.js vetur.config.ts volar.config.js vue.config.cjs vue.config.js vue.config.mjs vue.config.ts"><path fill="#757575" d="M15 2H6a2.006 2.006 0 0 0-2 2v22a2.006 2.006 0 0 0 2 2h16a2 2 0 0 0 2-2V11Zm3 22H6v-2h12Zm0-4H6v-2h12Zm0-4H6v-2h12Zm-4-4V4l8 8Z" /><path fill="#41b883" d="m14 16 8 14.093 8-14.024V16h-3.11l-4.843 8.49L17.225 16Z" /><path fill="#35495e" d="m17.225 16 4.821 8.492 4.844-8.491h-2.918l-1.906 3.342-1.9-3.343Z" /></symbol>
  <symbol id="file-icon-webassembly" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="wasm wat"><path fill="#7c4dff" d="M22 18h4v4h-4z" /><path fill="#7c4dff" d="M20 2a4 4 0 0 1-8 0H2v28h28V2Zm-2 24h-2v2h-4v-2h-2v2H6v-2H4V16h2v10h4V16h2v10h4V16h2Zm10 2h-2v-4h-4v4h-2V18h2v-2h4v2h2Z" /></symbol>
  <symbol id="file-icon-webpack" viewBox="0 0 24 24" stroke="none" fill="#000" data-filenames="webpack.base.cjs webpack.base.cts webpack.base.js webpack.base.mjs webpack.base.mts webpack.base.ts webpack.cjs webpack.client.cjs webpack.client.cts webpack.client.js webpack.client.mjs webpack.client.mts webpack.client.ts webpack.common.cjs webpack.common.cts webpack.common.js webpack.common.mjs webpack.common.mts webpack.common.ts webpack.config.babel.cjs webpack.config.babel.cts webpack.config.babel.js webpack.config.babel.mjs webpack.config.babel.mts webpack.config.babel.ts webpack.config.base.babel.cjs webpack.config.base.babel.cts webpack.config.base.babel.js webpack.config.base.babel.mjs webpack.config.base.babel.mts webpack.config.base.babel.ts webpack.config.base.cjs webpack.config.base.cts webpack.config.base.js webpack.config.base.mjs webpack.config.base.mts webpack.config.base.ts webpack.config.cjs webpack.config.client.cjs webpack.config.client.cts webpack.config.client.js webpack.config.client.mjs webpack.config.client.mts webpack.config.client.ts webpack.config.coffee webpack.config.common.babel.cjs webpack.config.common.babel.cts webpack.config.common.babel.js webpack.config.common.babel.mjs webpack.config.common.babel.mts webpack.config.common.babel.ts webpack.config.common.cjs webpack.config.common.cts webpack.config.common.js webpack.config.common.mjs webpack.config.common.mts webpack.config.common.ts webpack.config.cts webpack.config.dev.babel.cjs webpack.config.dev.babel.cts webpack.config.dev.babel.js webpack.config.dev.babel.mjs webpack.config.dev.babel.mts webpack.config.dev.babel.ts webpack.config.dev.cjs webpack.config.dev.cts webpack.config.dev.js webpack.config.dev.mjs webpack.config.dev.mts webpack.config.dev.ts webpack.config.js webpack.config.main.cjs webpack.config.main.cts webpack.config.main.js webpack.config.main.mjs webpack.config.main.mts webpack.config.main.ts webpack.config.mjs webpack.config.mts webpack.config.prod.babel.cjs webpack.config.prod.babel.cts webpack.config.prod.babel.js webpack.config.prod.babel.mjs webpack.config.prod.babel.mts webpack.config.prod.babel.ts webpack.config.prod.cjs webpack.config.prod.cts webpack.config.prod.js webpack.config.prod.mjs webpack.config.prod.mts webpack.config.prod.ts webpack.config.production.babel.cjs webpack.config.production.babel.cts webpack.config.production.babel.js webpack.config.production.babel.mjs webpack.config.production.babel.mts webpack.config.production.babel.ts webpack.config.production.cjs webpack.config.production.cts webpack.config.production.js webpack.config.production.mjs webpack.config.production.mts webpack.config.production.ts webpack.config.renderer.cjs webpack.config.renderer.cts webpack.config.renderer.js webpack.config.renderer.mjs webpack.config.renderer.mts webpack.config.renderer.ts webpack.config.server.cjs webpack.config.server.cts webpack.config.server.js webpack.config.server.mjs webpack.config.server.mts webpack.config.server.ts webpack.config.staging.babel.cjs webpack.config.staging.babel.cts webpack.config.staging.babel.js webpack.config.staging.babel.mjs webpack.config.staging.babel.mts webpack.config.staging.babel.ts webpack.config.staging.cjs webpack.config.staging.cts webpack.config.staging.js webpack.config.staging.mjs webpack.config.staging.mts webpack.config.staging.ts webpack.config.test.cjs webpack.config.test.cts webpack.config.test.js webpack.config.test.mjs webpack.config.test.mts webpack.config.test.ts webpack.config.ts webpack.config.vendor.cjs webpack.config.vendor.cts webpack.config.vendor.js webpack.config.vendor.mjs webpack.config.vendor.mts webpack.config.vendor.production.cjs webpack.config.vendor.production.cts webpack.config.vendor.production.js webpack.config.vendor.production.mjs webpack.config.vendor.production.mts webpack.config.vendor.production.ts webpack.config.vendor.ts webpack.cts webpack.dev.cjs webpack.dev.cts webpack.dev.js webpack.dev.mjs webpack.dev.mts webpack.dev.ts webpack.development.cjs webpack.development.cts webpack.development.js webpack.development.mjs webpack.development.mts webpack.development.ts webpack.dist.cjs webpack.dist.cts webpack.dist.js webpack.dist.mjs webpack.dist.mts webpack.dist.ts webpack.js webpack.mix.cjs webpack.mix.cts webpack.mix.js webpack.mix.mjs webpack.mix.mts webpack.mix.ts webpack.mjs webpack.mts webpack.prod.cjs webpack.prod.config.cjs webpack.prod.config.cts webpack.prod.config.js webpack.prod.config.mjs webpack.prod.config.mts webpack.prod.config.ts webpack.prod.cts webpack.prod.js webpack.prod.mjs webpack.prod.mts webpack.prod.ts webpack.production.cjs webpack.production.cts webpack.production.js webpack.production.mjs webpack.production.mts webpack.production.ts webpack.server.cjs webpack.server.cts webpack.server.js webpack.server.mjs webpack.server.mts webpack.server.ts webpack.test.cjs webpack.test.cts webpack.test.js webpack.test.mjs webpack.test.mts webpack.test.ts webpack.ts webpackfile.cjs webpackfile.cts webpackfile.js webpackfile.mjs webpackfile.mts webpackfile.ts"><path fill="#fafafa" fill-opacity=".785" d="m19.376 15.988-7.708 4.45-7.709-4.45v-8.9l7.709-4.451 7.708 4.45z" /><path fill="#90caf9" d="M12.286 1.98c-.21 0-.41.059-.57.179l-7.9 4.44c-.32.17-.53.5-.53.88v9c0 .38.21.711.53.881l7.9 4.44c.16.12.36.18.57.18s.41-.06.57-.18l7.9-4.44c.32-.17.53-.5.53-.88v-9c0-.38-.21-.712-.53-.882l-7.9-4.44a.95.95 0 0 0-.57-.179zm0 2.15 7 3.94v2.103h-.016v5.177h.016v.54l-7 3.939-7-3.94V8.07zm0 2.08-4.9 2.83 4.9 2.83 4.9-2.83zm-5 5.08v3.58l4 2.309v-3.58l-4-2.31zm10 0-4 2.308v3.58l4-2.308z" /><path fill="#0277bd" d="m12.286 6.21-4.9 2.83 4.9 2.83 4.9-2.83zm-5 5.08v3.58l4 2.309v-3.58l-4-2.31zm10 0-4 2.308v3.58l4-2.308z" /></symbol>
  <symbol id="file-icon-word" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="doc docx odt rtf"><path fill="#01579b" d="M6 2h8l6 6v12a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2m7 1.5V9h5.5zM7 13l1.5 7h2l1.5-3 1.5 3h2l1.5-7h1v-2h-4v2h1l-.9 4.2L13 15h-2l-1.1 2.2L9 13h1v-2H6v2z" /></symbol>
  <symbol id="file-icon-xml" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="ascx atom axaml axml bpmn csl csproj.user dita ditamap dmn dtd dtml ent fxml iml isml jmx jrxml launch manifest menu opml owl plist proj project publishsettings pubxml pubxml.user rdf resx rng rss shproj storyboard targets tld tmlanguage tmx vbproj vbproj.user wsdl wxi wxl wxs xbl xib xliff xml xml.dist xml.dist.sample xmp xoml xpdl xquery xsd xsl xslt xul" data-filenames=".htaccess"><path fill="#8bc34a" d="M13 9h5.5L13 3.5zM6 2h8l6 6v12a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V4c0-1.11.89-2 2-2m.12 13.5 3.74 3.74 1.42-1.41-2.33-2.33 2.33-2.33-1.42-1.41zm11.16 0-3.74-3.74-1.42 1.41 2.33 2.33-2.33 2.33 1.42 1.41z" /></symbol>
  <symbol id="file-icon-yaml" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="cff eyaml eyml winget yaml yaml-tmlanguage yaml-tmpreferences yaml-tmtheme yaml.dist yml yml.dist"><path fill="#ff5252" d="M13 9h5.5L13 3.5zM6 2h8l6 6v12c0 1.1-.9 2-2 2H6c-1.1 0-2-.9-2-2V4c0-1.1.9-2 2-2m12 16v-2H9v2zm-4-4v-2H6v2z" /></symbol>
  <symbol id="file-icon-yarn" viewBox="0 0 32 32" stroke="none" fill="#000" data-filenames=".yarn-integrity .yarnclean .yarnrc .yarnrc.yaml .yarnrc.yml yarn-error.log yarn.lock"><path fill="#0288d1" d="M27.575 23.967a9.9 9.9 0 0 0-3.751 1.726 22.6 22.6 0 0 1-5.537 2.504 1.55 1.55 0 0 1-.931.52 59 59 0 0 1-6.11.548c-1.102.008-1.777-.282-1.965-.735a1.49 1.49 0 0 1 .82-1.965 3.6 3.6 0 0 1-.486-.359c-.163-.162-.334-.487-.385-.367-.213.52-.324 1.794-.897 2.366-.786.795-2.273.53-3.153.069-.965-.513.069-1.718.069-1.718a.69.69 0 0 1-.94-.324 4.6 4.6 0 0 1-.632-2.794 5.2 5.2 0 0 1 1.674-2.76 8.84 8.84 0 0 1 .624-4.17 9.9 9.9 0 0 1 3-3.469S7.136 11.015 7.82 9.177c.444-1.196.623-1.187.769-1.239a3.44 3.44 0 0 0 1.375-.811 4.99 4.99 0 0 1 4.178-1.607s1.094-3.357 2.12-2.7a17.4 17.4 0 0 1 1.452 2.735s1.213-.71 1.35-.445a10.74 10.74 0 0 1 .495 5.81 13.3 13.3 0 0 1-2.46 5.127c-.129.214 1.47.889 2.477 3.683.932 2.554.103 4.699.248 4.938.026.043.034.06.034.06s1.068.085 3.213-1.24a8.05 8.05 0 0 1 4.05-1.52 1.026 1.026 0 0 1 .453 2Z" /></symbol>
  <symbol id="file-icon-zig" viewBox="0 0 32 32" stroke="none" fill="#000" data-extensions="zig zon"><path fill="#f9a825" d="M2 8h6v4H2zm8 0h12v4H10zm0 12h12v4H10zm14 0h2v4h-2zM8 20l-3 4H2V12h4v8zm14-8h-6l-6 8h6z" /><path fill="#f9a825" d="M16 20h-6l-6 8m12-16h6l6-8m2 4v16h-4V12h-2l3-4z" /></symbol>
  <symbol id="file-icon-zip" viewBox="0 0 24 24" stroke="none" fill="#000" data-extensions="001 7z apfs arj br brotli bz2 bzip2 cab cpio deb esd far fat gz gzip hfs lha liz lz lz4 lz5 lzh lzma lzma2 ntfs rar rpm squashfs swm tar taz tbz tbz2 tgz tlz tpz txz tz tzst tzstd wim xar xz z zip zst zstd"><path fill="#afb42b" d="M14 17h-2v-2h-2v-2h2v2h2m0-6h-2v2h2v2h-2v-2h-2V9h2V7h-2V5h2v2h2m5-4H5c-1.11 0-2 .89-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V5a2 2 0 0 0-2-2" /></symbol>
</svg>
<template id="web-logout"><button type="button" data-web-logout hidden><svg aria-hidden="true" viewBox="0 0 24 24"><path d="M10 4H5a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h5m6-13 5 5-5 5m-8-5h13"/></svg>退出登录<span data-web-name></span></button></template>
<main id="session" class="room" aria-label="对话">
  <section id="phone-home" aria-label="选择会话" hidden>
    <div id="home-intro">
      <header><h1 aria-label="Rewire"></h1><button type="button" data-web-logout hidden>退出登录</button></header>
      <div id="home-orbit" aria-hidden="true">
        <canvas></canvas>
        <svg class="art" viewBox="0 0 42 42"><use href="#mark"/></svg>
        <div id="home-signals"></div>
      </div>
      <p id="home-verse">此处，亦是远方</p>
      <p id="home-status" role="status"></p>
    </div>
    <div id="home-directory"></div>
  </section>
  <nav id="caption" aria-label="会话导航">
    <button type="button" id="picker-open" class="icon-button" aria-label="切换会话" data-tip="切换会话" aria-controls="picker" aria-expanded="false"><svg aria-hidden="true"><use href="#rw-collapse-sidebar"/></svg></button>
    <div id="phone-caption" hidden>
      <svg class="brand-icon" viewBox="0 0 42 42" aria-hidden="true"><use href="#mark"/></svg>
      <h1>
        <button type="button" id="phone-session" aria-haspopup="dialog" aria-controls="phone-picker" aria-expanded="false">
          <span id="phone-name">对话</span><svg class="session-chevron" aria-hidden="true"><use href="#rw-chevron-down"/></svg>
        </button>
        <button type="button" id="phone-host-open" aria-haspopup="dialog" aria-controls="host-dialog" disabled>
          <span id="phone-agent"></span>
        </button>
      </h1>
      <button type="button" id="phone-more" aria-haspopup="dialog" aria-controls="phone-sheet">更多</button>
    </div>
  </nav>
  <div class="room-grid">
    <section class="picker" id="picker" aria-label="选择会话">
      <div class="picker-head">
        <h2 aria-label="Rewire"><svg class="brand-icon" viewBox="0 0 42 42" aria-hidden="true"><use href="#mark"/></svg><svg class="wordmark" aria-hidden="true" xmlns="http://www.w3.org/2000/svg" width="61" height="18" viewBox="0 0 61 18">
  <path fill="#191919" fill-rule="evenodd" d="M0 16 V2 H5.9 C9.13 2 11.06 3.65 11.06 6.46 C11.06 8.67 9.91 10.15 7.84 10.72 L11.87 16 H8.95 L5.27 11.02 H2.43 V16 Z M2.43 8.93 H5.72 C7.59 8.93 8.59 8.09 8.59 6.49 C8.59 4.94 7.55 4.15 5.72 4.15 H2.43 Z M12.1 10.95 C12.1 7.76 14.13 5.58 17.16 5.58 C20.26 5.58 22.06 7.77 22.06 10.84 V11.62 H14.4 C14.6 13.43 15.7 14.36 17.42 14.36 C18.72 14.36 19.45 13.94 20.15 13.18 L21.68 14.35 C20.75 15.67 19.19 16.23 17.35 16.23 C14.16 16.23 12.1 14.13 12.1 10.95 Z M14.42 9.94 H19.81 C19.67 8.35 18.66 7.42 17.13 7.42 C15.66 7.42 14.65 8.31 14.42 9.94 Z M22.33 5.81 H24.79 L26.77 13.04 L29.08 5.81 H31.11 L33.45 13.04 L35.43 5.81 H37.8 L34.61 16 H32.37 L30.06 9.07 L27.8 16 H25.54 Z M39.01 5.81 H41.33 V16 H39.01 Z M43.46 16 V5.81 H45.72 V7.61 C46.41 6.2 47.62 5.55 49.27 5.55 H50.12 V7.89 H49.04 C46.93 7.89 45.78 9.07 45.78 11.28 V16 Z M50.45 10.95 C50.45 7.76 52.48 5.58 55.51 5.58 C58.61 5.58 60.41 7.77 60.41 10.84 V11.62 H52.75 C52.95 13.43 54.05 14.36 55.77 14.36 C57.07 14.36 57.8 13.94 58.5 13.18 L60.03 14.35 C59.1 15.67 57.54 16.23 55.7 16.23 C52.51 16.23 50.45 14.13 50.45 10.95 Z M52.77 9.94 H58.16 C58.02 8.35 57.01 7.42 55.48 7.42 C54.01 7.42 53 8.31 52.77 9.94 Z"/>
  <path fill="#191919" d="M38.7 2.65 C38.7 1.83 39.31 1.21 40.17 1.21 C41.04 1.21 41.64 1.83 41.64 2.65 C41.64 3.47 41.04 4.07 40.17 4.07 C39.31 4.07 38.7 3.47 38.7 2.65 Z"/>
</svg></h2>
        <span id="agent-count" class="sr-only"></span>
        <button type="button" id="picker-close" class="icon-button" aria-label="关闭会话列表" data-tip="关闭会话列表"><svg aria-hidden="true"><use href="#rw-close"/></svg></button>
      </div>
      <button type="button" id="archive-back" hidden aria-label="返回会话列表" data-tip="返回会话列表"><svg aria-hidden="true"><use href="#rw-arrow-left"/></svg>已归档<span></span></button>
      <div id="session-list"><p class="directory-note">正在查找会话…</p></div>
      <div id="archive-notice" role="status" hidden>
        <span></span><button type="button" id="archive-undo" hidden>撤销</button>
      </div>
      <div class="picker-foot">
        <button type="button" id="archive-open" aria-controls="session-list" hidden><svg aria-hidden="true"><use href="#rw-archive"/></svg>已归档<span></span></button>
        <button type="button" id="app-more" aria-label="应用菜单" data-tip="应用菜单" aria-haspopup="menu" aria-controls="app-menu" aria-expanded="false"></button>
        <div id="app-menu" role="menu" aria-label="应用菜单" hidden>
          <a role="menuitem" href="@DOWNLOAD@" download="@FILE@" data-sha256="@SHA256@" data-tip="Rewire Agent @VERSION@ · Windows x64"><svg aria-hidden="true"><use href="#rw-download"/></svg>下载代理<span>Windows x64</span></a>
          <button type="button" role="menuitem" id="install" hidden aria-haspopup="dialog"><svg aria-hidden="true"><use href="#rw-install"/></svg>添加到主屏幕</button>
        </div>
      </div>
    </section>
    <div id="rail-width" role="separator" aria-orientation="vertical" aria-label="调整侧边栏宽度" aria-controls="picker" aria-valuemin="168" aria-valuemax="480" aria-valuenow="200" tabindex="0"></div>
    <div class="conversation">
      <div class="room-head">
        <div class="room-heading">
          <span id="room-sub">正在连接…</span>
          <span id="room-status"></span>
          <h1 id="room-title" tabindex="-1">对话</h1>
          <button type="button" id="edit-session" aria-label="修改会话名称和图标" data-tip="名称和图标" aria-haspopup="dialog" aria-controls="appearance-dialog" disabled><svg aria-hidden="true"><use href="#rw-edit"/></svg></button>
          <button id="show-journal" hidden type="button" aria-label="会话时间线" data-tip="会话时间线" aria-haspopup="dialog" aria-controls="journal-dialog"><svg aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M3 10a9 9 0 1 1 2 8M3 5v5h5m4-3v5l4 2"/></svg><span>时间线</span></button>
          <span id="header-waiting"></span>
        </div>
        <section id="session-control" aria-label="会话状态与调用" hidden>
          <div class="session-strip">
            <span id="presence" role="status"></span>
            <button id="model" type="button" hidden aria-haspopup="dialog" aria-expanded="false" aria-controls="model-panel">
              <span id="model-title"></span><span id="effort"></span><i id="fast-divider" aria-hidden="true"></i>
              <span id="fast"></span>
              <svg class="arrow" aria-hidden="true"><use href="#rw-chevron-down"/></svg>
            </button>
            <button id="usage" type="button" aria-haspopup="dialog" aria-expanded="false" aria-controls="usage-panel">
              <svg class="meter" viewBox="0 0 16 16" aria-hidden="true"><circle cx="8" cy="8" r="6"/><circle id="used-arc" cx="8" cy="8" r="6" pathLength="100" transform="rotate(-90 8 8)"/></svg>
              <span class="meter-label">上下文</span><span id="percent">—</span>
              <svg class="arrow" aria-hidden="true"><use href="#rw-chevron-down"/></svg>
            </button>
            <button type="button" id="toggle-pause" disabled>暂停</button>
          </div>
          <div id="model-panel" class="flyout" tabindex="-1" role="dialog" aria-label="执行器与模型" hidden></div>
          <div id="usage-panel" class="flyout" tabindex="-1" role="dialog" aria-label="上下文用量" hidden>
            <p id="usage-hint"></p>
            <p>已用<span id="used-count"></span></p>
            <p>窗口容量<span id="window-count"></span></p>
            <button type="button" id="new-context" aria-haspopup="dialog" aria-controls="context-dialog" disabled><svg aria-hidden="true"><use href="#rw-context"/></svg>开启新上下文</button>
          </div>
        </section>
      </div>
      <div class="history" id="history" tabindex="0" role="log" aria-label="会话消息" aria-relevant="additions text" aria-live="polite"></div>
      <div id="welcome">
        <span class="room-icon"><svg class="brand-icon" viewBox="0 0 42 42" aria-hidden="true"><use href="#mark"/></svg></span>
        <h2 id="welcome-title">正在查找会话</h2>
        <p id="welcome-note"></p>
        <button id="connect-help" type="button" hidden>选择会话</button>
      </div>
      <div class="compose">
        <div id="room-warning" role="alert" hidden></div>
        <div id="archive-bar" hidden>
          <svg aria-hidden="true"><use href="#rw-archive"/></svg><span>会话已归档</span>
          <button type="button" id="archive-restore" hidden>移回列表</button>
        </div>
        <div id="phone-processing" hidden>
          <div id="phone-steps" tabindex="0" role="region" aria-label="本次调用的活动" hidden></div>
          <div id="phone-progress">
            <button type="button" id="phone-progress-toggle" aria-controls="phone-steps" aria-expanded="false">
              <span id="phone-headline" role="status" aria-atomic="true"></span>
              <span id="phone-elapsed" hidden></span>
              <svg class="spinner" aria-hidden="true"><use href="#rw-spinner"/></svg>
            </button>
            <button type="button" id="phone-latest" hidden>回到最新</button>
          </div>
        </div>
        <section id="call-queue" aria-label="当前调用与等待队列" hidden>
          <button type="button" class="grip" id="hide-calls" aria-label="收起调用队列" data-tip="收起调用队列"></button>
          <h3 id="queue-title">调用队列<span id="call-count"></span></h3>
          <div id="queue-rows" tabindex="0"></div>
        </section>
        <div class="writebox">
          <button id="show-calls" class="grip" type="button" aria-label="展开调用队列" data-tip="调用队列" aria-expanded="false" aria-controls="call-queue" disabled></button>
          <textarea rows="1" id="question" aria-label="发送给当前会话的消息" maxlength="8000" placeholder="输入消息…" disabled></textarea>
          <div id="mixed-editor" hidden role="textbox" aria-label="发送给当前会话的消息" aria-multiline="true" contenteditable="false" enterkeyhint="enter" spellcheck="false"></div>
          <input type="file" id="phone-files" hidden multiple>
          <div id="recorder" hidden role="group" aria-label="录音">
            <span id="voice-clock">00:00</span><span id="voice-levels" aria-hidden="true"></span>
            <button type="button" id="discard-voice" aria-label="取消录音"><svg aria-hidden="true"><use href="#rw-close"/></svg></button>
            <button type="button" id="pause-voice" aria-label="暂停录音"><svg aria-hidden="true"><use href="#rw-pause"/></svg></button>
            <button type="button" id="finish-voice" aria-label="结束并插入"><svg aria-hidden="true"><use href="#rw-stop"/></svg></button>
          </div>
          <div class="send-row">
            <button type="button" id="attach" class="media-tool" disabled aria-label="添加附件" data-tip="添加附件或粘贴文件和截图"><svg aria-hidden="true"><use href="#rw-add"/></svg></button>
            <span id="send-note" role="status">正在检查节点状态…</span>
            <button type="button" id="voice" class="media-tool" disabled aria-label="语音输入" data-tip="语音输入"><svg aria-hidden="true"><use href="#rw-mic"/></svg></button>
            <button type="button" id="send" aria-label="发送" aria-keyshortcuts="Enter" data-tip="发送" disabled><svg aria-hidden="true"><use href="#rw-send"/></svg></button>
          </div>
        </div>
        <div id="phone-config" role="group" aria-label="当前会话配置" hidden>
          <button type="button" id="phone-model" aria-haspopup="dialog" aria-controls="phone-sheet">
            <span id="phone-model-name"></span><span id="phone-effort"></span><span id="phone-fast" hidden>Fast</span>
          </button>
          <button type="button" id="phone-usage" aria-haspopup="dialog" aria-controls="phone-sheet">
            上下文 <span id="phone-percent"></span>
          </button>
        </div>
      </div>
    </div>
  </div>
  <div id="archive-menu" role="menu" aria-label="会话操作" hidden>
    <button type="button" id="pin-action" role="menuitem" hidden></button>
    <button type="button" id="group-session" role="menuitem" hidden><svg aria-hidden="true"><use href="#session-icon-folder"/></svg><span>移动到分组</span></button>
    <button type="button" id="sort-session" role="menuitem" hidden><svg aria-hidden="true"><use href="#rw-chevron-up"/></svg>调整顺序</button>
    <button type="button" id="archive-action" role="menuitem"></button>
    <p id="archive-hint" hidden>请等任务结束后再归档</p>
  </div>
  <div id="group-menu" role="menu" aria-label="更多操作" hidden>
    <button type="button" role="menuitem" data-command="session"><svg aria-hidden="true"><use href="#rw-chat"/></svg>新建会话</button>
    <button type="button" role="menuitem" data-command="create-group"><svg aria-hidden="true"><use href="#session-icon-folder"/></svg><span>新建分组</span></button>
    <button type="button" role="menuitem" data-command="project"><svg aria-hidden="true"><use href="#session-icon-layers"/></svg>新建项目</button>
    <button type="button" role="menuitem" data-command="project-icon" hidden><svg aria-hidden="true"><use href="#rw-edit"/></svg>更换项目图标</button>
    <button type="button" role="menuitem" data-command="rename-group"><svg aria-hidden="true"><use href="#rw-edit"/></svg>重命名</button>
    <button type="button" role="menuitem" data-command="move-group"><svg aria-hidden="true"><use href="#session-icon-branch"/></svg>移动分组</button>
    <button type="button" role="menuitem" data-command="order-row" hidden><svg aria-hidden="true"><use href="#rw-chevron-up"/></svg>调整顺序</button>
    <button type="button" role="menuitem" data-command="dissolve-group"><svg aria-hidden="true"><use href="#session-icon-layers"/></svg>解散分组</button>
    <button type="button" role="menuitem" data-command="host-status" aria-controls="host-dialog" hidden><svg aria-hidden="true"><use href="#rw-pulse"/></svg>查看主机状态</button>
  </div>
  <dialog id="file-viewer" aria-labelledby="file-name" aria-describedby="file-location">
    <div class="file-head">
      <button id="file-back" type="button" aria-label="返回文件列表" title="返回文件列表"><svg aria-hidden="true"><use href="#rw-arrow-left"/></svg></button>
      <div class="file-label">
        <span id="file-location"></span>
        <span id="file-icon" aria-hidden="true"></span>
        <h2 id="file-name" tabindex="-1"></h2>
      </div>
      <div class="file-modes" hidden>
        <button id="file-rendered" type="button" aria-pressed="true">预览</button>
        <button id="file-raw" type="button" aria-pressed="false">原文</button>
      </div>
      <button id="file-refresh" type="button" aria-label="重新读取文件" title="重新读取文件"><svg aria-hidden="true"><use href="#rw-reset"/></svg></button>
      <button id="file-close" type="button" aria-label="关闭文件预览" title="关闭文件预览 (Esc)"><svg aria-hidden="true"><use href="#rw-close"/></svg></button>
    </div>
    <div id="file-body" tabindex="0" role="region" aria-label="文件内容"></div>
  </dialog>
  <dialog id="project-dialog" aria-labelledby="project-title" aria-describedby="project-host">
    <form id="project-form" autocomplete="off">
      <header><h2 id="project-title" tabindex="-1">新建项目</h2><p id="project-host"></p></header>
      <div id="project-body" class="sheet-body">
        <label for="project-name" id="project-name-label">项目名称</label>
        <div class="project-identity">
          <span id="project-preview" aria-hidden="true"></span>
          <input id="project-name" maxlength="128" spellcheck="false" placeholder="输入项目名称" required>
          <bdi id="project-current" hidden></bdi>
        </div>
        <fieldset id="project-icons" aria-labelledby="project-icon-label">
          <div class="project-icon-heading">
            <span id="project-icon-label">项目图标</span>
            <button type="button" id="project-more" aria-expanded="false" aria-controls="project-icon-groups project-grid"><span>更多图标</span><svg aria-hidden="true"><use href="#rw-chevron-down"/></svg></button>
          </div>
          <div id="project-icon-groups" role="group" aria-label="图标分类" hidden></div>
          <div id="project-grid"></div>
          <div class="project-upload-row">
            <button type="button" id="project-photo" aria-label="使用这张图片" hidden></button>
            <input id="project-file" type="file" accept="image/png,image/jpeg,image/webp" hidden>
            <button type="button" id="project-upload"><svg aria-hidden="true"><use href="#rw-upload"/></svg><span>上传图标</span></button>
            <span>PNG、JPG 或 WebP，最大 5 MB</span>
          </div>
        </fieldset>
        <div id="project-directory">
          <label for="project-path">项目目录</label>
          <div class="project-path-bar">
            <button id="project-up" type="button" aria-label="上一级" title="上一级"><svg aria-hidden="true"><use href="#rw-chevron-up"/></svg></button>
            <input id="project-path" aria-label="目标主机上的目录" placeholder="选择目录或粘贴路径" spellcheck="false" maxlength="4096">
            <button id="project-go" type="button">前往</button>
          </div>
          <div id="project-choices" role="group" aria-label="可选目录"></div>
        </div>
      </div>
      <p id="project-message" role="status"></p>
      <footer><button id="project-cancel" type="button">取消</button>
        <button id="project-save" type="submit">创建项目</button></footer>
    </form>
  </dialog>
  <dialog id="group-dialog" aria-labelledby="group-title" aria-describedby="group-path group-message">
    <form id="group-form">
      <h2 id="group-title"></h2>
      <p id="group-path"></p>
      <label id="group-field">分组名称<input id="group-name" autocomplete="off" spellcheck="false" placeholder="例如，需求整理" /></label>
      <fieldset id="group-destinations" hidden><legend class="sr-only">目标位置</legend></fieldset>
      <p id="group-message" role="status"></p>
      <div><button type="button" id="group-cancel">取消</button><button type="submit" id="group-save">保存</button></div>
    </form>
  </dialog>
  <div id="directory-tabs" role="group" aria-label="切换列表" hidden>
    <button type="button" id="sessions-tab" aria-pressed="true" aria-controls="session-list">会话</button>
    <button type="button" id="chats-tab" aria-pressed="false" aria-controls="dm-section">聊天<span id="chats-unread" class="dm-count" hidden></span></button>
  </div>
  <dialog id="phone-picker" aria-labelledby="picker-title">
    <div class="sheet-head">
      <h2 id="picker-title" tabindex="-1" autofocus>切换会话</h2>
    </div>
  </dialog>
  <dialog id="session-actions" aria-labelledby="session-actions-title">
    <div class="sheet-head">
      <h2 id="session-actions-title" tabindex="-1" autofocus></h2>
      <button type="button" id="session-actions-close" aria-label="关闭会话操作"><svg aria-hidden="true"><use href="#rw-close"/></svg></button>
    </div>
  </dialog>
  <dialog id="phone-sheet" aria-labelledby="sheet-title">
    <div class="sheet-head">
      <button type="button" id="sheet-back" aria-label="返回会话详情" hidden><svg aria-hidden="true"><use href="#rw-chevron-left"/></svg></button>
      <h2 id="sheet-title" tabindex="-1" autofocus>会话详情</h2>
      <button type="button" id="sheet-close" aria-label="关闭"><svg aria-hidden="true"><use href="#rw-close"/></svg></button>
    </div>
    <div class="sheet-body">
      <div id="phone-info">
        <div class="sheet-identity">
          <strong id="sheet-name"></strong>
          <button type="button" id="sheet-host-open" aria-haspopup="dialog" aria-controls="host-dialog">
            <span id="sheet-agent"></span><svg aria-hidden="true"><use href="#rw-chevron-right"/></svg>
          </button>
        </div>
      </div>
      <div id="phone-actions" hidden>
        <button type="button" id="phone-details" aria-controls="phone-info" disabled><svg aria-hidden="true"><use href="#rw-info"/></svg>会话详情</button>
        <button type="button" id="phone-journal" hidden aria-haspopup="dialog" aria-controls="journal-dialog"><svg aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M3 10a9 9 0 1 1 2 8M3 5v5h5m4-3v5l4 2"/></svg>会话时间线</button>
        <button type="button" id="menu-appearance" aria-haspopup="dialog" aria-controls="appearance-dialog" disabled><svg aria-hidden="true"><use href="#rw-edit"/></svg>名称和图标</button>
        <p>键盘回车换行，点发送按钮发送消息。</p>
      </div>
    </div>
  </dialog>
  <dialog id="journal-dialog" aria-labelledby="journal-title" aria-describedby="journal-session">
    <header><h2 id="journal-title">会话时间线</h2><span id="journal-session"></span>
      <button type="button" id="journal-close" aria-label="关闭时间线" autofocus><svg aria-hidden="true"><use href="#rw-close"/></svg></button>
    </header>
    <div id="journal-views" role="tablist" aria-label="会话详情">
      <button type="button" role="tab" aria-selected="true" aria-controls="journal-pane" id="journal-all">时间线</button>
      <button type="button" role="tab" aria-selected="false" aria-controls="journal-pane" id="journal-activity" tabindex="-1">活动</button>
      <button type="button" role="tab" aria-selected="false" aria-controls="queue-rows" id="journal-queue" tabindex="-1" hidden>调用队列</button>
    </div>
    <div id="journal-pane" role="tabpanel" aria-labelledby="journal-all">
      <div id="journal-rows" tabindex="0" role="region" aria-label="活动记录"></div>
      <span id="journal-status" role="status" hidden></span>
      <button type="button" id="journal-latest" aria-controls="journal-rows" hidden><svg aria-hidden="true"><use href="#rw-last"/></svg>回到最新</button>
    </div>
  </dialog>
  <dialog id="host-dialog" aria-labelledby="host-title">
    <div class="sheet-head">
      <h2 id="host-title" tabindex="-1" autofocus>主机状态</h2>
      <button type="button" id="host-close" aria-label="关闭主机状态"><svg aria-hidden="true"><use href="#rw-close"/></svg></button>
    </div>
    <div class="sheet-body" id="host-body">
      <div class="host-identity">
        <strong id="host-name"></strong>
        <span id="host-state" role="status"></span>
        <span id="host-version"></span>
      </div>
      <p id="host-note"></p>
      <div id="host-resources" hidden>
        <h3>整机资源</h3>
        <div id="host-charts"></div>
        <div id="host-disks"></div>
        <div id="host-quota"></div>
      </div>
    </div>
    <div id="host-foot" hidden><button id="host-back" type="button">返回会话</button></div>
  </dialog>
  <template id="context-template">
  <dialog id="context-dialog" aria-labelledby="context-title" aria-describedby="context-target context-note">
    <h2 id="context-title">开启新上下文？</h2>
    <p id="context-target"></p>
    <p id="context-note">聊天记录和会话设置都会保留。从下一条消息起，模型不会自动带入此前的对话。</p>
    <div><button type="button" id="context-cancel" autofocus>取消</button><button type="button" id="context-confirm">开启</button></div>
  </dialog>
  <dialog id="appearance-dialog" aria-labelledby="appearance-title">
    <form id="appearance-form">
      <div class="sheet-head">
        <h2 id="appearance-title" tabindex="-1" autofocus>名称和图标</h2>
        <button type="button" id="appearance-close" aria-label="关闭" title="关闭"><svg aria-hidden="true"><use href="#rw-close"/></svg></button>
      </div>
      <div class="sheet-body" id="appearance-body">
        <div class="appearance-device">
          <svg aria-hidden="true"><use href="#rw-monitor"/></svg>
          <span id="appearance-agent"></span>
        </div>
        <div class="appearance-heading">
          <label for="appearance-name">会话名称</label>
          <span id="appearance-count"></span>
        </div>
        <div class="appearance-identity">
          <div id="appearance-preview" aria-hidden="true"></div>
          <input id="appearance-name" type="text" placeholder="输入会话名称" autocomplete="off" required aria-describedby="appearance-count appearance-note">
        </div>
        <div class="appearance-heading">
          <span id="appearance-icon-title">会话图标</span>
          <button type="button" id="appearance-more" aria-controls="appearance-picker" aria-expanded="false"><span>更多图标</span><svg aria-hidden="true"><use href="#rw-chevron-down"/></svg></button>
        </div>
        <div id="appearance-picker" class="compact" role="group" aria-labelledby="appearance-icon-title">
          <div id="appearance-groups" role="group" aria-label="图标分类" hidden></div>
          <div id="appearance-icons"></div>
          <div class="appearance-files">
            <button type="button" id="appearance-custom" aria-label="使用这张图片" title="使用这张图片" hidden></button>
            <input id="appearance-file" type="file" accept="image/png,image/jpeg,image/webp" hidden>
            <button type="button" id="appearance-upload" aria-label="上传图标" title="上传图片 · PNG、JPG、WebP，最大 5 MB"><svg aria-hidden="true"><use href="#rw-upload"/></svg><span>上传图标</span></button>
            <span>PNG、JPG 或 WebP，最大 5 MB</span>
          </div>
        </div>
        <p id="appearance-note" role="status"></p>
      </div>
      <div class="appearance-actions">
        <button type="button" id="appearance-cancel">取消</button>
        <button type="submit" id="appearance-save">保存</button>
      </div>
    </form>
  </dialog>
  </template>

</main>'
]

{ #category : 'node sessions' }
RwHomePage class >> chatScript [
    ^ '(()=>{
const el=id=>document.getElementById(id);
async function sessionFetch(options){
  const response=await fetch("/node/sessions",{...options,credentials:"same-origin"});
  if((response.status===401||response.status===403)&&response.headers?.get("X-Rewire-Login")==="required"){
    window.dispatchEvent(new Event("rewire-sign-in"));
    throw Error("请重新登录");
  }
  return response;
}
const room=el("session"),picker=el("session-list");
const list=el("history"),input=el("question"),send=el("send"),note=el("send-note"),warn=el("room-warning");
const title=el("room-title"),sub=el("room-sub");
const phone=!!navigator.userAgentData?.mobile||/Android|iPhone|iPad|iPod|Mobile/i.test(navigator.userAgent)||
  (navigator.platform==="MacIntel"&&navigator.maxTouchPoints>1);
let canWrite=null;
const narrow=matchMedia("(max-width:739px)");
// Keep desktop keyboard shortcuts when the window is narrow.
const handset=phone&&(narrow.matches||Math.min(screen.width||innerWidth,screen.height||innerHeight)<740);
const opener=el(handset?"phone-session":"picker-open");
const phonePicker=el("phone-picker");
const singleColumn=()=>handset||narrow.matches;
const template=el("context-template");
template.replaceWith(template.content.cloneNode(true));
const start=el("new-context"),dialog=el("context-dialog");
let confirmation=null;
function available(){
  return canWrite&&!isArchived()&&!posting&&view?.id===id&&target?.group.ready&&!view.pending&&!view.control?.busy&&view.stored
    &&!!view.binding&&!!view.revision&&view.canStartContext===true;
}
function targetName(){return agentTitle(target.group)+" · "+target.entry.name}
function current(c){
  return c&&available()&&id===c.id&&view.binding===c.binding&&view.revision===c.revision&&targetName()===c.name;
}
function dismiss(){
  confirmation=null;
  if(dialog.open)dialog.close();
}
function openContext(){
  if(!available()||dialog.open)return;
  confirmation={id,binding:view.binding,revision:view.revision,name:targetName()};
  el("context-target").textContent=confirmation.name;
  mobile?.close();closePanel();
  dialog.showModal();
}
start.addEventListener("click",openContext);
el("context-cancel").addEventListener("click",dismiss);
dialog.addEventListener("cancel",()=>{confirmation=null});
el("context-confirm").addEventListener("click",()=>{
  const c=confirmation;
  if(!current(c)||!dialog.open){dismiss();return}
  dismiss();
  sync({op:"new-context",binding:c.binding,revision:c.revision});
});
const storageKey="rewire.tab.session.v1";
// Remember only the selected id across a refresh. Text lives in this page, per session.
const drafts=new Map(),unconfirmed=new Map(),labels=new Map();
const missingSend="尚未查到发送记录。重发相同内容会沿用原请求编号。";
const uncertainSend="发送结果暂未确认，正在核对记录。";
let id="",view=null,groups=[],target=null,posting=false,issue="",cycle=0,poll;
let autoChoose=true,signature="",pickerAction=null;
let direct=null,showChats=false;
const archiveOpen=el("archive-open"),archiveBack=el("archive-back"),restore=el("archive-restore");
const archiveMenu=el("archive-menu"),archiveAction=el("archive-action"),archiveNotice=el("archive-notice");
const pinAction=el("pin-action"),actionSheet=el("session-actions");
const appMore=el("app-more"),appMenu=el("app-menu");
let inArchive=false,menuEntry=null,menuOutline=null,undoEntry=null,noticeTimer;
function isArchived(entry=target?.entry){return entry?.archivedAt!=null}
function directory(group){return group.sessions.concat(group.archivedSessions||[])}
function movable(entry){return canWrite&&entry&&!entry.main&&!!entry.archiveBinding}
function pinnable(entry){return phone&&canWrite&&entry&&!isArchived(entry)&&!!entry.pinBinding}
function hasActions(entry,group){return movable(entry)||pinnable(entry)||grouping.canMove(entry,group)||grouping.canSort(entry,group)}
function working(entry){return entry.busy||entry.waiting||entry.pending}
function showArchive(open){
  projects.preview.close();hideActions();
  if(open)direct?.leave();
  if(direct&&!handset)direct.section.hidden=open;
  inArchive=open;
  picker.scrollTop=0;
  drawPicker();
  if(handset&&open&&el("phone-home").contains(picker))archiveBack.scrollIntoView({block:"nearest"});
  (open?archiveBack:archiveOpen).focus({preventScroll:true});
}
function hideAppMenu(refocus=false){
  if(appMenu.hidden)return;
  appMenu.hidden=true;
  appMore.setAttribute("aria-expanded","false");
  if(refocus)appMore.focus({preventScroll:true});
}
function menuItems(menu){return [...menu.querySelectorAll(''[role="menuitem"]:not([hidden]):not(:disabled)'')]}
function openAppMenu(last=false){
  hideActions();
  appMenu.hidden=false;
  appMore.setAttribute("aria-expanded","true");
  menuItems(appMenu).at(last?-1:0).focus({preventScroll:true});
}
appMore.addEventListener("click",()=>appMenu.hidden?openAppMenu():hideAppMenu(true));
appMore.addEventListener("keydown",e=>{
  if(e.key!=="ArrowDown"&&e.key!=="ArrowUp")return;
  e.preventDefault();openAppMenu(e.key==="ArrowUp");
});
function menuKeys(e,close){
  if(e.key==="Tab"){close(true);return}
  if(e.key===" "&&e.target.matches("a")){e.preventDefault();e.target.click();return}
  if(!["ArrowUp","ArrowDown","Home","End"].includes(e.key))return;
  e.preventDefault();
  const items=menuItems(e.currentTarget),step=e.key==="ArrowUp"?-1:1;
  if(!items.length)return;
  const index=e.key==="Home"?0:e.key==="End"?items.length-1:(items.indexOf(e.target)+step+items.length)%items.length;
  items[index].focus({preventScroll:true});
}
appMenu.addEventListener("keydown",e=>menuKeys(e,hideAppMenu));
if(!handset)archiveMenu.addEventListener("keydown",e=>menuKeys(e,hideActions));
appMenu.addEventListener("click",e=>{
  if(e.target.closest(''[role="menuitem"]''))hideAppMenu(true);
},true);
function hideActions(refocus=false){
  if(!menuEntry)return;
  const button=picker.querySelector(''.session-more[aria-expanded="true"]'');
  menuEntry=menuOutline=null;archiveMenu.hidden=true;
  button?.setAttribute("aria-expanded","false");
  button?.parentNode.classList.remove("menu-open");
  if(actionSheet.open)actionSheet.close();
  if(refocus)button?.focus({preventScroll:true});
}
function updateArchiveAction(entry){
  archiveAction.disabled=!!working(entry);
  el("archive-hint").hidden=archiveAction.hidden||!archiveAction.disabled;
}
function openActions(button,last=false){
  const {entry,group}=find(button.dataset.actions)||{};
  const same=menuEntry?.id===entry?.id;
  hideActions();
  if(same||!hasActions(entry)||posting)return;
  menuEntry=entry;
  menuOutline=group.outline?.binding;
  button.setAttribute("aria-expanded","true");
  button.parentNode.classList.add("menu-open");
  const archived=isArchived(entry);
  el("group-session").hidden=!grouping.canMove(entry,group);
  el("sort-session").hidden=!grouping.canSort(entry,group);
  pinAction.hidden=!pinnable(entry);
  if(!pinAction.hidden)pinAction.replaceChildren(svgIcon("session-icon-pin"),entry.pinOrder>0?"取消置顶":"置顶会话");
  archiveAction.hidden=!movable(entry);
  archiveAction.replaceChildren(actionIcon(archived?"reset":"archive"),archived?"移回列表":"归档会话");
  updateArchiveAction(entry);
  archiveMenu.hidden=false;
  if(handset){
    el("session-actions-title").textContent=entry.name;
    actionSheet.showModal();
    return;
  }
  placeMenu(archiveMenu,button,last);
}
function placeMenu(menu,button,last=false,focus=true){
  const rect=button.getBoundingClientRect(),width=menu.offsetWidth,height=menu.offsetHeight;
  menu.style.left=Math.max(6,Math.min(rect.left,innerWidth-width-6))+"px";
  menu.style.top=Math.max(6,rect.bottom+height+10>innerHeight?rect.top-height-4:rect.bottom+4)+"px";
  if(focus)menuItems(menu).at(last?-1:0)?.focus({preventScroll:true});
}
function notice(message,undo=null){
  clearTimeout(noticeTimer);
  undoEntry=undo;
  archiveNotice.querySelector("span").textContent=message;
  el("archive-undo").hidden=!undo;
  archiveNotice.hidden=false;
  noticeTimer=setTimeout(()=>{archiveNotice.hidden=true;undoEntry=null},6500);
}
function moveSession(entry){
  hideActions();
  if(!movable(entry)||posting)return;
  const latest=find(entry.id)?.entry;
  // The user may press Undo before the first directory refresh returns.
  if(!latest||(entry!==undoEntry&&latest.archiveBinding!==entry.archiveBinding)){
    notice("会话已变化，请重新选择");return;
  }
  if(working(latest)){notice("请等任务结束后再归档");return}
  archiveNotice.hidden=true;
  sync({op:isArchived(entry)?"unarchive":"archive",binding:entry.archiveBinding},entry.id);
}
archiveOpen.addEventListener("click",()=>showArchive(true));
archiveBack.addEventListener("click",()=>showArchive(false));
pinAction.addEventListener("click",()=>{
  const entry=menuEntry;
  hideActions(true);
  if(!pinnable(entry)||posting)return;
  sync({op:entry.pinOrder>0?"unpin":"pin",binding:entry.pinBinding},entry.id);
});
archiveAction.addEventListener("click",()=>moveSession(menuEntry));
el("archive-undo").addEventListener("click",()=>moveSession(undoEntry));
restore.addEventListener("click",()=>{if(isArchived())moveSession(target.entry)});
if(!handset){
  picker.addEventListener("scroll",()=>hideActions(),{passive:true});
  window.addEventListener("resize",()=>hideActions());
}
const editSession=el("edit-session"),menuAppearance=el("menu-appearance");
const appearance=el("appearance-dialog"),nameField=el("appearance-name"),iconGrid=el("appearance-icons");
const symbols=new Map([...document.querySelectorAll("symbol[data-icon]")].map(s=>[s.dataset.icon,s]));
const iconGroups=el("appearance-groups"),uploadIcon=el("appearance-upload"),fileIcon=el("appearance-file");
const customIcon=el("appearance-custom"),previewIcon=el("appearance-preview");
const moreIcons=el("appearance-more"),iconPicker=el("appearance-picker");
const categories=[...new Set([...symbols.values()].map(s=>s.dataset.group))];
let editing=null;
function isPhoto(key){
  return typeof key==="string"&&key.length===6919&&/^rgba36:[A-Za-z0-9+/]{6912}$/.test(key);
}
function sessionIcon(key){
  if(isPhoto(key)){
    const canvas=document.createElement("canvas");
    canvas.setAttribute("aria-hidden","true");canvas.className="session-symbol";
    canvas.width=canvas.height=36;
    const ctx=canvas.getContext("2d");
    if(ctx){
      const image=ctx.createImageData(36,36),bytes=atob(key.slice(7));
      for(let i=0;i<bytes.length;i++)image.data[i]=bytes.charCodeAt(i);
      ctx.putImageData(image,0,0);
      return canvas;
    }
  }
  return svgIcon((symbols.get(key)||symbols.get("chat")).id,"session-symbol");
}
function svgIcon(id,cls){
  const svg=document.createElementNS("http://www.w3.org/2000/svg","svg");
  const use=document.createElementNS(svg.namespaceURI,"use");
  use.setAttribute("href","#"+id);
  svg.setAttribute("aria-hidden","true");
  if(cls)svg.setAttribute("class",cls);
  svg.append(use);
  return svg;
}
function actionIcon(key,cls){return svgIcon("rw-"+key,cls)}
function branchTitle(button,expanded,icon,title){
  button.classList.add("tree-toggle");
  button.setAttribute("aria-expanded",String(expanded));
  button.append(actionIcon("chevron-down","tree-arrow"),sessionIcon(icon),label("span",title,"pick-name"));
}
function editable(){
  return !!(canWrite&&!isArchived()&&!posting&&view?.id===id&&view.binding&&Number.isSafeInteger(target?.entry.appearanceVersion));
}
function matchesName(entry,name){return entry.name===name||entry.key===name}
function checkAppearance(){
  if(!editing)return false;
  const c=editing,name=nameField.value.trim();
  const group=c.owner&&find(c.owner)?.group,creating=posting==="create";
  const stale=c.owner?(!canWrite||!group?.ready||group.createBinding!==c.binding||
    (c.folder&&group.outline?.binding!==c.outlineBinding))
    :!editable()||id!==c.id||view.binding!==c.binding||target.entry.appearanceVersion!==c.version;
  const matches=group?directory(group).filter(item=>matchesName(item,name)):[];
  c.existing=matches.length===1?matches[0]:null;
  const count=[...name].length;
  el("appearance-count").textContent=count+" / 64";
  const invalid=!name||count>64||/[\x00-\x1f\x7f-\x9f\u2028-\u202e\u2066-\u2069]/u.test(name);
  const note=el("appearance-note");
  note.textContent=creating?"正在新建会话…":stale?"连接、分组或会话已变化，请取消后重新打开。":!name?"请输入会话名称。":invalid?"请使用不超过 64 个字符的单行名称。":
    c.loading?"正在处理图片…":isArchived(c.existing)?"「"+c.existing.name+"」已归档，可打开查看。":c.existing?"已存在「"+c.existing.name+"」，可直接打开，原图标不变。":
    matches.length?"有多个同名会话，请换个名称。":c.error||"";
  nameField.setAttribute("aria-invalid",String(invalid));
  nameField.disabled=el("appearance-close").disabled=el("appearance-cancel").disabled=creating;
  const busy=c.loading||stale||creating||matches.length>0;
  uploadIcon.disabled=customIcon.disabled=moreIcons.disabled=busy;
  for(const button of iconGroups.children)button.disabled=busy;
  for(const button of iconGrid.children)button.disabled=busy;
  el("appearance-save").textContent=c.existing?"打开会话":c.owner?"新建":"保存";
  el("appearance-save").disabled=c.loading||stale||invalid||!!posting||matches.length>1||(!c.owner&&name===c.name&&c.icon===c.originalIcon);
  return !el("appearance-save").disabled;
}
function selectIcon(key){
  editing.icon=key;
  editing.error="";
  previewIcon.replaceChildren(sessionIcon(key));
  for(const button of iconGrid.children)button.setAttribute("aria-pressed",String(button.dataset.icon===key));
  customIcon.setAttribute("aria-pressed",String(key===editing.custom));
  checkAppearance();
}
function drawIcons(){
  const {expanded,group,icon,custom}=editing;
  iconPicker.classList.toggle("compact",!expanded);
  moreIcons.setAttribute("aria-expanded",String(expanded));
  moreIcons.querySelector("span").textContent=expanded?"收起":"更多图标";
  iconGroups.hidden=!expanded;
  uploadIcon.hidden=!expanded&&!!custom;
  for(const b of iconGroups.children)b.setAttribute("aria-pressed",String(b.dataset.group===group));
  const keys=[...symbols.keys()];
  const visible=expanded?keys.filter(k=>symbols.get(k).dataset.group===group):keys.slice(0,7);
  if(!expanded&&symbols.has(icon)&&!visible.includes(icon))visible[6]=icon;
  iconGrid.replaceChildren();
  for(const key of visible){
    const symbol=symbols.get(key);
    const button=document.createElement("button");
    button.type="button";button.dataset.icon=key;
    button.title=symbol.dataset.title;
    button.setAttribute("aria-label",symbol.dataset.title);
    button.setAttribute("aria-pressed",String(editing.icon===key));
    button.append(sessionIcon(key));
    button.addEventListener("click",()=>selectIcon(key));iconGrid.append(button);
  }
  checkAppearance();
}
moreIcons.addEventListener("click",()=>{
  editing.expanded=!editing.expanded;
  drawIcons();
});
for(const group of categories){
  const b=document.createElement("button");
  b.type="button";b.textContent=group;b.dataset.group=group;
  b.addEventListener("click",()=>{editing.group=group;drawIcons()});iconGroups.append(b);
}
function setCustom(key){
  editing.custom=key;
  customIcon.hidden=!key;
  customIcon.replaceChildren();
  if(key)customIcon.append(sessionIcon(key));
  const action=key?"更换图片":"上传图标";
  uploadIcon.querySelector("span").textContent=action;
  uploadIcon.setAttribute("aria-label",action);
  uploadIcon.hidden=!editing.expanded&&!!key;
}
async function thumbnail(file){
  if(file.size>5*1024*1024)throw Error("请选择不超过 5 MB 的图片。");
  const head=String.fromCharCode(...new Uint8Array(await file.slice(0,12).arrayBuffer()));
  const type=head.startsWith("\x89PNG\r\n\x1a\n")?"image/png":
    head.startsWith("\xff\xd8\xff")?"image/jpeg":head.startsWith("RIFF")&&head.slice(8)==="WEBP"?"image/webp":null;
  if(!type)throw Error("请选择 PNG、JPG 或 WebP 图片。");
  // Decode from the selected file in this browser. No original bytes or filename enter a request.
  const image=await createImageBitmap(new Blob([file],{type})).catch(()=>{throw Error("无法读取图片，请换一张图片。")});
  try{
    const {width:w,height:h}=image;
    if(!w||!h||w>8192||h>8192||w*h>24000000)throw Error("图片尺寸过大，请换一张图片。");
    const side=Math.min(w,h),canvas=document.createElement("canvas");
    canvas.width=canvas.height=36;
    const ctx=canvas.getContext("2d");
    ctx.imageSmoothingQuality="high";
    ctx.drawImage(image,(w-side)/2,(h-side)/2,side,side,0,0,36,36);
    const {data}=ctx.getImageData(0,0,36,36);
    if(!data.some((v,i)=>i%4===3&&v))throw Error("图标完全透明，请换一张图片。");
    return "rgba36:"+btoa(String.fromCharCode(...data));
  }finally{image.close()}
}
uploadIcon.addEventListener("click",()=>fileIcon.click());
customIcon.addEventListener("click",()=>{if(editing?.custom)selectIcon(editing.custom)});
fileIcon.addEventListener("change",async()=>{
  const file=fileIcon.files[0],draft=editing;
  fileIcon.value="";
  if(!file||!draft||draft.loading||!appearance.open)return;
  draft.loading=true;draft.error="";checkAppearance();
  try{
    const key=await thumbnail(file);
    if(editing!==draft||!appearance.open)return;
    setCustom(key);selectIcon(key);
  }catch(e){
    draft.error=e.message||"图片处理失败，请重试。";
  }finally{
    draft.loading=false;
    if(editing===draft&&appearance.open)checkAppearance();
  }
});
function openAppearance(){
  if(!editable()||appearance.open)return;
  const {name,icon,appearanceVersion}=target.entry;
  openIdentity(target.group,{id,binding:view.binding,version:appearanceVersion,name,icon});
}
function openCreate(owner,folder=""){
  const group=find(owner)?.group;
  if(!canWrite||posting||appearance.open||!group?.ready||!group.createBinding)return;
  let n=2,name;
  do{name="会话 "+String(n++).padStart(2,"0")}while(directory(group).some(item=>matchesName(item,name)));
  openIdentity(group,{owner,binding:group.createBinding,name,icon:"chat",folder,outlineBinding:group.outline?.binding});
}
function openIdentity(group,draft){
  const {name,icon}=draft;
  editing={...draft,originalIcon:icon,loading:false,
    expanded:false,group:symbols.get(icon)?.dataset.group||categories[0]};
  el("appearance-title").textContent=draft.owner?"新建会话":"名称和图标";
  const agent=el("appearance-agent");
  agent.textContent=agent.title=draft.folder?grouping.path(group,draft.folder):agentTitle(group);
  nameField.value=name;
  setCustom(isPhoto(icon)?icon:null);
  drawIcons();
  selectIcon(icon);
  mobile?.close();closePanel();
  appearance.showModal();
  el("appearance-body").scrollTop=0;
  el("appearance-title").focus({preventScroll:true});
}
// Match the model sheet. A click in the sheet''s own padding isn''t a dismissal.
function onBackdrop(sheet,close){
  sheet.addEventListener("click",e=>{
    if(e.target!==sheet)return;
    const box=sheet.getBoundingClientRect();
    if(e.clientY<box.top||e.clientY>box.bottom||e.clientX<box.left||e.clientX>box.right)close();
  });
}
onBackdrop(appearance,()=>{if(posting!=="create")appearance.close()});
el("appearance-title").addEventListener("keydown",e=>{
  if(e.key!=="Enter"||e.isComposing||e.repeat||e.ctrlKey||e.altKey||e.metaKey||e.shiftKey)return;
  e.preventDefault();
  if(!el("appearance-save").disabled)el("appearance-form").requestSubmit(el("appearance-save"));
});
editSession.addEventListener("click",openAppearance);
menuAppearance.addEventListener("click",openAppearance);
nameField.addEventListener("input",()=>{if(editing)editing.error="";checkAppearance()});
appearance.addEventListener("cancel",event=>{if(posting==="create")event.preventDefault()});
appearance.addEventListener("close",()=>{if(!appearance.open)editing=null});
for(const key of ["appearance-cancel","appearance-close"])el(key).addEventListener("click",()=>appearance.close());
el("appearance-form").addEventListener("submit",event=>{
  event.preventDefault();
  if(!appearance.open||!checkAppearance())return;
  const {binding,version,icon,owner,existing}=editing;
  const name=nameField.value.trim();
  if(existing){appearance.close();inArchive=isArchived(existing);drawPicker();choose(existing.id);return}
  if(owner){
    const {folder,outlineBinding}=editing;
    sync({op:"create-session",binding,name,icon,...(folder?{folder,outlineBinding}:{})},owner);
    return;
  }
  editing=null;appearance.close();
  sync({op:"appearance",binding,appearanceVersion:version,name,icon});
});
function readChoice(){
  try{
    const saved=sessionStorage.getItem(storageKey);
    return /^node_[0-9a-f]{56}$/.test(saved)?saved:"";
  }catch{return ""}
}
function rememberDraft(edited=false){
  if(!id)return;
  const value=input.value;
  const mixed=media.snapshot();
  if(!value&&!mixed){drafts.delete(id);return}
  // Keep the same object when only the selection moves. A fresh edit, even
  // of the same text, must survive a late acknowledgement for an old send.
  let draft=drafts.get(id);
  if(edited||draft?.value!==value){
    draft={value};
    drafts.set(id,draft);
  }
  draft.start=input.selectionStart;draft.end=input.selectionEnd;
  draft.direction=input.selectionDirection;draft.top=input.scrollTop;
  if(mixed)Object.assign(draft,mixed);
  return draft;
}
function setChoice(value){
  if(value)home?.close();
  progress.clear();
  media.leave();rememberDraft();
  mobile?.close();dismiss();closePanel();
  if(appearance.open)appearance.close();
  id=value;view=null;posting=false;issue="";
  expandQueue(false);lastQueue="";queueRows.replaceChildren();
  const draft=drafts.get(id);
  input.value=draft?.value||"";
  media.restore(draft);
  clearTimeout(poll);cycle++;
  list.replaceChildren();
  size();
  if(draft&&!draft.parts){
    const restore=()=>{
      input.setSelectionRange(draft.start,draft.end,draft.direction);
      input.scrollTop=draft.top;
    };
    restore();
    // A touch on the picker may collapse the restored range at the end of
    // the click. Do not override a subsequent switch, edit or user focus.
    requestAnimationFrame(()=>{
      if(id===value&&drafts.get(id)===draft&&document.activeElement!==input)restore();
    });
  }else input.scrollTop=0;
  try{if(id)sessionStorage.setItem(storageKey,id)}catch{}
}
function find(key){
  for(const group of groups){
    const entry=directory(group).find(row=>row.id===key);
    if(entry)return {group,entry};
  }
  return null;
}
// Preserve both ends of long host names, including the distinguishing suffix.
// Keep the natural flex basis independent of the shortened visible text.
let hostLabel="",measure;
function fitHostLabel(){
  if(handset||!hostLabel||!sub.clientWidth)return;
  measure??=document.createElement("canvas").getContext("2d");
  if(!measure)return;
  measure.font=getComputedStyle(sub).font;
  const width=Math.ceil(measure.measureText(hostLabel).width)+1;
  if(sub.style.getPropertyValue("--host-width")!==width+"px")sub.style.setProperty("--host-width",width+"px");
  const available=sub.clientWidth+.5;
  const fits=text=>measure.measureText(text).width<=available;
  let text=hostLabel;
  if(!fits(text)){
    const letters=Array.from(text);
    for(let n=Math.min(letters.length-1,64);n>1;n--){
      text=letters.slice(0,n>>1).join("")+"…"+letters.slice(-Math.ceil(n/2)).join("");
      if(fits(text))break;
    }
  }
  if(sub.textContent!==text)sub.textContent=text;
}
if(!handset&&typeof ResizeObserver!=="undefined")new ResizeObserver(fitHostLabel).observe(sub);
function heading(name,detail,status=""){
  el("room-status").textContent=status;
  title.textContent=title.dataset.tip=name;
  title.classList.toggle("selected",target?.entry.id===id);
  if(handset){
    el("phone-name").textContent=name;
    opener.setAttribute("aria-label",name+"，切换会话");
  }else if(target?.entry.id===id)title.prepend(sessionIcon(target.entry.icon));
  if(hostLabel!==detail){
    sub.textContent=hostLabel=detail;
    sub.setAttribute("aria-label",detail);
    fitHostLabel();
  }
  sub.dataset.tip=detail;
  if(!direct?.active())document.title="Rewire · "+name;
}
const strip=el("session-control"),togglePause=el("toggle-pause"),queue=el("call-queue"),showCalls=el("show-calls");
const queueRows=el("queue-rows"),activity=el("phone-processing");
let lastQueue="";
function keepBottom(change){
  const pinned=list.scrollHeight-list.scrollTop-list.clientHeight<32;
  change();
  if(pinned)list.scrollTop=list.scrollHeight;
}
function expandQueue(open,tab){
  open=!!(open&&view?.control);
  keepBottom(()=>{
    if(open)progress.collapse();
    queue.hidden=!open;
    showCalls.setAttribute("aria-expanded",String(open));
    const hasTabs=queue.classList.contains("with-history"),panel=hasTabs?"会话详情":"调用队列";
    showCalls.setAttribute("aria-label",(open?"收起":"展开")+panel);
    showCalls.dataset.tip=open?"收起"+panel:hasTabs?"活动、时间线和调用队列":panel;
    if(hasTabs)journal.drawer(open,tab);
    else if(open)drawQueue();
  });
}
function grip(button,direction,action){
  // A drag that generated a click must still change the drawer only once.
  let start=null,dragged=false;
  button.addEventListener("pointerdown",e=>{
    if(e.button!==0||!e.isPrimary)return;
    start=e.clientY;dragged=false;button.setPointerCapture(e.pointerId);
  });
  button.addEventListener("pointermove",e=>{
    if(start===null||!button.hasPointerCapture(e.pointerId))return;
    if(Math.abs(e.clientY-start)>=8){
      dragged=true;
      if(direction*(e.clientY-start)>0){start=null;expandQueue(direction<0)}
    }
  });
  button.addEventListener("lostpointercapture",()=>{start=null});
  button.addEventListener("click",e=>{if(!dragged||!e.detail)action(e);dragged=false});
}
grip(showCalls,-1,e=>{
  expandQueue(queue.hidden);
  if(!e.detail&&!queue.hidden)queue.querySelector(''[role="tab"][aria-selected="true"]'')?.focus({preventScroll:true});
});
function collapseQueue(){
  expandQueue(false);
  showCalls.focus({preventScroll:true});
}
grip(el("hide-calls"),1,collapseQueue);
togglePause.addEventListener("click",()=>{
  if(!view?.control||view.id!==id||posting||togglePause.disabled||!canWrite)return;
  sync({op:view.control.paused?"resume":"pause",binding:view.binding,controlVersion:view.control.version});
});
function elapsed(at){
  const delta=Math.max(0,Math.floor(Date.now()/1000)-at);
  return delta<60?delta+" 秒":Math.floor(delta/60)+" 分 "+delta%60+" 秒";
}
function phase(call,paused){
  return {pausing:"正在暂停",suspended:paused?"等待继续":"等待接续",connecting:"正在启动",finishing:"正在收尾",queued:"排队中"}[call.state]||"正在处理";
}
function cancelButton(call){
  if(!canWrite||!call?.canCancel||!view.control.online||!target?.group.ready)return null;
  const session=id,binding=view.binding,controlVersion=view.control.version,callId=call.id;
  const pending=posting==="cancel";
  const button=label("button",pending?"正在取消…":"取消本次","phone-cancel");
  button.type="button";button.disabled=!!posting;
  button.title="仅取消本次调用，已完成的操作不会撤销";
  button.addEventListener("click",()=>{
    const c=view?.control;
    if(!canWrite||posting||!target?.group.ready||id!==session||view?.binding!==binding||
        !c?.online||c.version!==controlVersion||!c.currentCall?.canCancel||c.currentCall.id!==callId)return;
    sync({op:"cancel-call",binding,controlVersion,callId});
  });
  return button;
}
function callItem(call,caption,current=false){
  const item=label("article","","call-entry"),time=label("span",elapsed(call.at),"call-age");
  time.dataset.at=String(call.at);
  time.title=new Date(call.at*1000).toLocaleString("zh-CN",{hour12:false});
  const detail=label("p",call.source+" · "+(call.async?"异步":"同步")+" · 已过 ");
  detail.append(time);
  const cancel=current&&cancelButton(call);
  if(cancel)item.append(cancel);
  item.append(label("strong",caption+"　"+call.summary),detail,label("p",call.selector+"  "+call.id,"call-id"));
  return item;
}
function drawQueue(){
  if(queue.hidden||queueRows.hidden||!view?.control)return;
  const c=view.control,stamp=JSON.stringify([id,c,view.binding,canWrite,posting,target?.group.ready]);
  if(stamp===lastQueue){
    for(const time of queueRows.querySelectorAll(".call-age"))time.textContent=elapsed(+time.dataset.at);
    return;
  }
  lastQueue=stamp;
  const top=queueRows.scrollTop,current=c.currentCall,rows=document.createDocumentFragment();
  if(!current&&!c.waitingCalls.length){
    rows.append(label("p","没有正在处理或排队的调用。","call-empty"));
  }else{
    rows.append(current?callItem(current,phase(current,c.paused),true):label("p","暂无当前调用","call-empty"));
    if(!c.waitingCalls.length)rows.append(label("p","没有排队的调用","call-empty"));
    c.waitingCalls.forEach((call,i)=>rows.append(callItem(call,"排队 "+(i+1))));
  }
  queueRows.replaceChildren(rows);queueRows.scrollTop=top;
}
function sessionControls(){
  const c=isArchived()?null:view?.control;
  strip.hidden=showCalls.disabled=!c;
  if(!c){el("header-waiting").textContent="";progress.clear();expandQueue(false);closePanel();return}
  const call=c.currentCall,state=call?.state,waiting=c.waitingCalls.length,pausing=state==="pausing";
  let text=state==="finishing"?"收尾中":state==="suspended"?"待续":state==="queued"?"排队中":call?"处理中":waiting||c.busy?"排队中":"空闲";
  let color=c.busy?"active":"idle";
  if(!target?.group.ready||!c.online){color="offline";text="离线"}
  else if(pausing){color="active";text="正在暂停"}
  else if(c.paused){color="paused";text="已暂停 · "+(!call&&waiting?"排队 "+waiting:text)}
  const presence=el("presence");
  presence.dataset.state=color;
  if(presence.textContent!==text)presence.textContent=text;
  presence.title=text;
  el("call-count").textContent=String(waiting);
  el("call-count").hidden=!waiting;
  el("header-waiting").textContent=waiting?"排队 "+waiting:"";
  if(!handset)el("room-status").textContent=color==="offline"?"离线":"";
  progress.update();
  togglePause.classList.toggle("resume",c.paused&&!pausing);
  togglePause.disabled=!canWrite||!c.online||!target.group.ready||!!posting||pausing||(!c.supported&&!c.paused);
  const caption=pausing?"正在暂停…":c.paused?"继续":!c.supported?"需升级":"暂停";
  const name=pausing?"正在暂停会话":c.paused?"继续会话":c.supported?"暂停会话":caption;
  if(togglePause.getAttribute("aria-label")!==name){
    togglePause.setAttribute("aria-label",name);
    const icon=actionIcon(pausing?"spinner":c.paused?"play":"pause",pausing?"spinner":"");
    const upgrade=!c.supported&&!c.paused&&!pausing;
    togglePause.classList.toggle("upgrade",upgrade);
    togglePause.replaceChildren(...(handset?[icon,name]:upgrade?[caption]:[icon]));
  }
  togglePause.dataset.tip=!canWrite?"此设备仅可查看会话":color==="offline"?"会话已离线":!c.supported&&!c.paused?"请更新执行电脑上的 Rewire":c.paused?"继续原调用，再按顺序处理队列":"暂停处理，保留当前调用和队列";
  drawQueue();
  syncPanels();
}
const model=el("model"),usage=el("usage"),modelPanel=el("model-panel"),usagePanel=el("usage-panel");
let editor=null;
const executorOf=setting=>setting.executor||"codex";
const executorName=value=>value==="opencode"?"OpenCode":value==="pi"?"Pi":"Codex";
const modelLabel=(kind,id)=>kind==="opencode"?id:id.replace(/^openrouter\//,"");
const shortModel=id=>id.split("/").at(-1);
const publisher=id=>id.includes("/")?id.split("/")[0]:"其他";
function pretty(name){
  if(name==="default")return "默认";
  if(name==="xhigh")return "XHigh";
  if(name.startsWith("gpt-")){
    const [version,...suffix]=name.slice(4).split("-");
    return "GPT-"+version+(suffix.length?" "+pretty(suffix.join("-")):"");
  }
  return name[0].toUpperCase()+name.slice(1);
}
function closePanel(restore=false){
  const focus=!modelPanel.hidden?model:!usagePanel.hidden?usage:null;
  editor=null;
  modelPanel.hidden=usagePanel.hidden=true;
  model.setAttribute("aria-expanded","false");usage.setAttribute("aria-expanded","false");
  if(focus)mobile?.panelChanged();
  if(restore&&focus)focus.focus({preventScroll:true});
}
function placePanel(){
  if(handset)return;
  for(const [panel,button] of [[modelPanel,model],[usagePanel,usage]]){
    if(panel.hidden)continue;
    const anchor=button.getBoundingClientRect(),container=strip.parentElement.getBoundingClientRect();
    panel.style.left=Math.max(0,Math.min(anchor.left-container.left,container.width-panel.offsetWidth))+"px";
    panel.style.maxHeight=Math.max(88,window.innerHeight-container.bottom-16)+"px";
  }
}
function syncPanels(){
  const p=view.execution;
  model.hidden=!p;
  usage.disabled=!view.binding;
  const u=view.contextUsage;
  const ratio=u&&u.window>0?100*u.used/u.window:null;
  const amount=ratio===null?"—":ratio.toFixed(1)+"%";
  const hint="上下文 "+amount+"，查看用量或开启新上下文";
  usage.setAttribute("aria-label",hint);usage.dataset.tip=hint;
  el("percent").textContent=amount;
  el("used-arc").setAttribute("stroke-dasharray",Math.min(100,ratio||0)+" 100");
  usage.classList.toggle("nearly-full",ratio>=90);
  el("usage-hint").textContent=ratio===null?"暂无当前上下文的用量记录":"按最近一次用量估算，单位为 Token";
  el("used-count").textContent=u?u.used.toLocaleString("en-US"):"—";
  el("window-count").textContent=u?u.window.toLocaleString("en-US"):"—";
  if(p){
    const cur=p.current,kind=executorOf(cur),external=kind!=="codex",name=external?shortModel(cur.model):pretty(cur.model),effort=pretty(cur.effort),fast=cur.fast?"开":"关";
    const short=external?name:name.replace(/^GPT-/,"");
    const title=el("model-title");
    title.textContent=short;
    if(external)delete title.dataset.short;
    else title.dataset.short=short.split(" ")[0];
    el("effort").textContent=effort;
    el("fast-divider").hidden=el("fast").hidden=external;
    el("fast").textContent=external?"":"Fast "+fast;
    model.classList.toggle("accelerated",cur.fast);
    model.dataset.tip=external?executorName(kind)+"，模型 "+modelLabel(kind,cur.model)+"，思考强度 "+effort:"Codex，模型 "+name+"，思考强度 "+effort+"，Fast "+fast;
    model.setAttribute("aria-label","会话设置，"+model.dataset.tip);
    model.disabled=!!posting;
  }
  if(editor){
    if(!p||editor.id!==id||editor.binding!==view.binding||editor.profile!==JSON.stringify(p)
        ||editor.writable!==canWrite||editor.ready!==target.group.ready){
      mobile?.close();closePanel();issue="连接或设置已变化，请重新打开模型设置。";
    }else if(editor.busy!==!!(view.control.busy||view.pending)){
      editor.busy=!!(view.control.busy||view.pending);drawModel();
    }
  }
  placePanel();
}
function panelButton(key,text,action){
  const button=label("button",text);
  button.type="button";button.id=key;
  button.addEventListener("click",action);
  return button;
}
function drawModel(focus){
  const {draft:d,page}=editor,p=view.execution;
  const editable=canWrite&&target.group.ready&&p.options.length>0;
  const kind=executorOf(d),external=kind!=="codex",switching=kind!==executorOf(p.current);
  const options=p.options.filter(o=>executorOf(o)===kind);
  const selected=options.find(item=>item.id===d.model);
  const grouped=external&&!handset;
  const valid=selected?.efforts.includes(d.effort)&&(!d.fast||selected.fast)&&!(switching&&editor.busy);
  const body=document.createDocumentFragment();
  const focused=focus||document.activeElement?.id;
  function go(page,key){editor.page=page;drawModel(key)}
  if(page!=="overview"){
    const models=page==="models",executors=page==="executors",vendors=page==="publishers";
    const caption=executors?"执行器":vendors?"厂商":models?"模型":"思考强度";
    const back=panelButton("back-options",caption,()=>{
      if(models&&grouped)go("publishers","back-options");
      else go("overview",vendors?"models":page);
    });
    back.prepend(actionIcon("chevron-left"));body.append(back);
    const items=label("div","","option-list");
    const choices=executors?[...new Set(p.options.map(executorOf))]:
      vendors?[...new Set(options.map(o=>publisher(o.id)))].sort():models?options.map(o=>o.id):selected?.efforts||[];
    const render=query=>{
      const nodes=[];
      choices.forEach((choice,i)=>{
        if(models&&grouped&&publisher(choice)!==editor.publisher)return;
        const title=executors?executorName(choice):vendors?(choice==="openrouter"&&kind==="pi"?"路由":pretty(choice)):
          external&&models?(grouped?(kind==="opencode"?choice.slice(choice.indexOf("/")+1):shortModel(choice)):modelLabel(kind,choice)):pretty(choice);
        if(query&&!choice.toLowerCase().includes(query)&&!title.toLowerCase().includes(query))return;
        const button=panelButton("option-"+i,title,()=>{
          if(vendors){editor.publisher=choice;return go("models","back-options")}
          if(executors&&choice!==kind){
            if(editor.busy)return;
            editor.draft=choice===executorOf(p.current)?{...p.current}:
              {...(choice!=="codex"?{executor:choice}:{}),model:"",effort:choice==="opencode"?"default":"high",fast:false};
            if(!editor.draft.model)return go(choice!=="codex"&&!handset?"publishers":"models","back-options");
          }else if(models){
            const option=options[i];
            d.model=option.id;
            if(!option.efforts.includes(d.effort))d.effort=option.efforts.includes("high")?"high":option.efforts[0];
            if(!option.fast)d.fast=false;
          }else if(!executors)d.effort=choice;
          go("overview",page);
        });
        const checked=choice===(executors?kind:vendors?d.model&&publisher(d.model):models?d.model:d.effort);
        button.disabled=executors&&editor.busy&&!checked;
        button.setAttribute("aria-pressed",String(checked));
        if(checked)button.append(actionIcon("check"));
        nodes.push(button);
      });
      items.replaceChildren(...(nodes.length?nodes:[label("p",vendors?"没有匹配的厂商":"没有匹配的模型","option-note")]));
      items.scrollTop=0;
    };
    if(external&&(models||vendors)){
      const search=document.createElement("input");
      search.type="search";search.id="model-search";search.placeholder=vendors?"搜索厂商":grouped?"搜索模型":"搜索模型或厂商";
      search.setAttribute("aria-label",search.placeholder);
      search.addEventListener("input",()=>render(search.value.trim().toLowerCase()));
      body.append(search);
    }
    render("");body.append(items);
  }else{
    const hasChoice=p.options.some(o=>executorOf(o)!==kind);
    const rows=[["executors","executor","执行器",executorName(kind)],
      ["models","model","模型",d.model?(external?modelLabel(kind,d.model):pretty(d.model)):"请选择模型"],
      ["efforts","effort","思考强度",selected?pretty(d.effort):"—"]];
    for(const [key,glyph,caption,value] of rows){
      const button=panelButton(key,caption,()=>go(grouped&&key==="models"?"publishers":key,"back-options"));
      button.prepend(actionIcon(glyph));
      button.append(label("span",value),actionIcon("chevron-right","next"));
      button.title=value;
      button.disabled=!editable||(key==="efforts"&&!selected)||(key==="executors"&&(editor.busy||!hasChoice));
      body.append(button);
    }
    if(!external){
      const fast=panelButton("switch-fast","Fast",()=>{d.fast=!d.fast;drawModel()});
      fast.setAttribute("role","switch");fast.setAttribute("aria-checked",String(d.fast));
      fast.disabled=!editable||!selected?.fast;
      fast.prepend(actionIcon("fast"));fast.append(label("span",d.fast?"开":"关"),label("i","","switch"));
      fast.dataset.tip=editable&&!selected?.fast?"当前模型不支持 Fast":"回复更快，用量更高";
      body.append(fast);
    }
    const busyHint=hasChoice?"空闲后可切换执行器，设置下轮生效":"模型设置将在下次调用时生效";
    const note=!target.group.ready?"代理离线，暂时无法修改":!canWrite?"此设备仅可查看模型设置":
      !p.options.length?"当前电脑未提供可选模型，请检查代理版本或连接。":editor.busy?busyHint:
      !valid&&d.model?"当前配置不可用，请重新选择。":"";
    if(note)body.append(label("p",note,"option-note"));
    const actions=label("div","","panel-actions");
    if(editable){
      const reset=panelButton("reset-options","恢复默认",()=>{
        editor.draft={model:"gpt-6.3-astra",effort:"high",fast:false};drawModel();
      });
      reset.disabled=editor.busy&&executorOf(p.current)!=="codex";
      reset.prepend(actionIcon("reset"));if(p.options.some(o=>executorOf(o)==="codex"&&o.id==="gpt-6.3-astra"&&o.efforts.includes("high")))actions.append(reset);
    }
    actions.append(panelButton("cancel-options",editable?"取消":"关闭",()=>closePanel(true)));
    if(editable){
      const save=panelButton("save-options",switching?"切换":"保存",()=>{
        if(posting||!editor||editor.id!==id||view?.binding!==editor.binding||!canWrite||!valid)return;
        closePanel(true);
        if(switching||Object.keys(d).some(k=>p.current[k]!==d[k]))sync({op:"configure",binding:view.binding,serial:p.serial,settings:d});
      });
      save.disabled=!valid;
      actions.append(save);
    }
    body.append(actions);
  }
  modelPanel.replaceChildren(body);placePanel();
  if(handset){
    mobile.panelChanged();
    if(focused==="back-options")el("sheet-title").focus({preventScroll:true});
  }
  const next=focused&&el(focused);
  if(next&&modelPanel.contains(next))next.focus({preventScroll:true});
}
function openPanel(button,panel){
  const open=panel.hidden;
  closePanel();
  if(!open||button.disabled||button.hidden||!view?.binding)return;
  panel.hidden=false;button.setAttribute("aria-expanded","true");
  mobile?.showInfo();
  if(button===model){
    const p=view.execution;
    editor={id,binding:view.binding,profile:JSON.stringify(p),draft:{...p.current},page:"overview",
      writable:canWrite,ready:target.group.ready,busy:!!(view.control.busy||view.pending)};
    drawModel();
  }
  placePanel();panel.focus({preventScroll:true});
}
model.addEventListener("click",()=>openPanel(model,modelPanel));
usage.addEventListener("click",()=>openPanel(usage,usagePanel));
function controls(){keepBottom(updateControls)}
function sendIndicator(sending){
  const icon=send.querySelector("svg");
  icon.classList.toggle("spinner",sending);
  icon.querySelector("use").setAttribute("href",sending?"#rw-spinner":"#rw-send");
  send.setAttribute("aria-busy",String(sending));
  send.setAttribute("aria-label",sending?"发送中":"发送");
}
function updateControls(){
  journal.update();
  const archived=isArchived();
  room.classList.toggle("archived",archived);
  el("archive-bar").hidden=!archived;
  restore.hidden=!archived||!movable(target.entry);
  restore.disabled=!!posting;
  el("archive-undo").disabled=!canWrite||!!posting;
  sessionControls();
  sendIndicator(posting===true);
  editSession.disabled=menuAppearance.disabled=!editable();
  editSession.hidden=!handset&&(!view||!canWrite||archived);
  if(appearance.open)checkAppearance();
  grouping.validate();
  const active=canWrite&&!archived&&view?.id===id&&target?.group.ready;
  const enabled=available();
  start.disabled=!enabled;
  start.dataset.tip=canWrite===false?"此设备仅可查看会话":enabled?"保留聊天记录，从下一条消息开始使用新上下文"
    :posting||view?.pending?"请等待当前任务结束":!active?"请先选择可用的会话"
    :!view.stored?"请等待聊天记录保存":"当前已是新上下文";
  const empty=!input.value.trim()&&!media.hasParts();
  send.dataset.tip=posting===true?"":canWrite===false?"此设备仅可查看会话":!active?"会话上线后可发送":posting?"正在提交请求":view?.control?.busy||view?.control?.paused?"发送并排队"
    :empty?"输入消息后即可发送":handset?"发送":"发送  Enter · Shift + Enter 换行";
  if(confirmation&&!current(confirmation)){
    dismiss();issue="会话状态已变化，请核对后再开启新上下文。";
  }
  input.disabled=!canWrite||archived||view?.id!==id||!!posting;
  const queued=view?.control?.paused||view?.control?.busy||view?.control?.waitingCalls.length;
  input.placeholder=handset&&queued?"输入消息，发送后排队":view?.control?.paused?"会话已暂停，发送后将排队":view?.control?.busy?"输入下一条消息，发送后排队":"输入消息…";
  send.disabled=!active||posting||(!view?.control&&!!view?.pending)||empty||input.value.length>8000;
  note.textContent=canWrite===false?"此设备仅可查看":posting==="new-context"?"正在开启新上下文…":posting==="appearance"?"正在保存名称和图标…":posting==="control"?"正在更新…":posting==="configure"?"正在保存模型设置…":posting==="create"?"正在创建会话…":posting?"":!view?(id?"等待会话连接":"选定会话后即可发送"):!active?"重新上线后可发送":
    input.value.length>7500?input.value.length+" / 8000":handset&&view.control?.paused?"会话已暂停":"";
  warn.textContent=issue||(view?.stored===false?"记录暂未写入磁盘，重启服务后可能丢失。":"");
  warn.hidden=!warn.textContent;
  if(!warn.hidden)warn.prepend(actionIcon("warn","warning-icon"));
  media.update();
  hostPage.update();
  mobile?.update();
}
function welcome(title,body,help=false){
  el("welcome-title").textContent=title;
  el("welcome-note").textContent=body;
  el("connect-help").hidden=!help;
  el("welcome").hidden=list.childElementCount>0;
}
// The bundled lexer is local. Only build known elements, never insert model HTML.
const marked = (()=>{
const module = {exports:{}}, exports = module.exports;
/*
# License information

## Contribution License Agreement

If you contribute code to this project, you are implicitly allowing your code
to be distributed under the MIT license. You are also implicitly verifying that
all code is your original work. `</legalese>`

## Marked

Copyright (c) 2018+, MarkedJS (https://github.com/markedjs/)
Copyright (c) 2011-2018, Christopher Jeffrey (https://github.com/chjj/)

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in
all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
THE SOFTWARE.

## Markdown

Copyright © 2004, John Gruber
http://daringfireball.net/
All rights reserved.

Redistribution and use in source and binary forms, with or without modification, are permitted provided that the following conditions are met:

* Redistributions of source code must retain the above copyright notice, this list of conditions and the following disclaimer.
* Redistributions in binary form must reproduce the above copyright notice, this list of conditions and the following disclaimer in the documentation and/or other materials provided with the distribution.
* Neither the name “Markdown” nor the names of its contributors may be used to endorse or promote products derived from this software without specific prior written permission.

This software is provided by the copyright holders and contributors “as is” and any express or implied warranties, including, but not limited to, the implied warranties of merchantability and fitness for a particular purpose are disclaimed. In no event shall the copyright owner or contributors be liable for any direct, indirect, incidental, special, exemplary, or consequential damages (including, but not limited to, procurement of substitute goods or services; loss of use, data, or profits; or business interruption) however caused and on any theory of liability, whether in contract, strict liability, or tort (including negligence or otherwise) arising in any way out of the use of this software, even if advised of the possibility of such damage.

*/
/**
 * marked v16.4.2 - a markdown parser
 * Copyright (c) 2018-2025, MarkedJS. (MIT License)
 * Copyright (c) 2011-2018, Christopher Jeffrey. (MIT License)
 * https://github.com/markedjs/marked
 */

/**
 * DO NOT EDIT THIS FILE
 * The code in this file is generated from files in ./src/
 */
(function(g,f){if(typeof exports=="object"&&typeof module<"u"){module.exports=f()}else if("function"==typeof define && define.amd){define("marked",f)}else {g["marked"]=f()}}(typeof globalThis < "u" ? globalThis : typeof self < "u" ? self : this,function(){var exports={};var __exports=exports;var module={exports};
"use strict";var G=Object.defineProperty;var Re=Object.getOwnPropertyDescriptor;var Te=Object.getOwnPropertyNames;var Oe=Object.prototype.hasOwnProperty;var we=(l,e)=>{for(var t in e)G(l,t,{get:e[t],enumerable:!0})},ye=(l,e,t,n)=>{if(e&&typeof e=="object"||typeof e=="function")for(let r of Te(e))!Oe.call(l,r)&&r!==t&&G(l,r,{get:()=>e[r],enumerable:!(n=Re(e,r))||n.enumerable});return l};var Pe=l=>ye(G({},"__esModule",{value:!0}),l);var gt={};we(gt,{Hooks:()=>S,Lexer:()=>x,Marked:()=>A,Parser:()=>b,Renderer:()=>P,TextRenderer:()=>$,Tokenizer:()=>y,defaults:()=>T,getDefaults:()=>_,lexer:()=>kt,marked:()=>k,options:()=>at,parse:()=>ht,parseInline:()=>ct,parser:()=>dt,setOptions:()=>lt,use:()=>ut,walkTokens:()=>pt});module.exports=Pe(gt);function _(){return{async:!1,breaks:!1,extensions:null,gfm:!0,hooks:null,pedantic:!1,renderer:null,silent:!1,tokenizer:null,walkTokens:null}}var T=_();function N(l){T=l}var I={exec:()=>null};function d(l,e=""){let t=typeof l=="string"?l:l.source,n={replace:(r,i)=>{let s=typeof i=="string"?i:i.source;return s=s.replace(m.caret,"$1"),t=t.replace(r,s),n},getRegex:()=>new RegExp(t,e)};return n}var Se=(()=>{try{return!!new RegExp("(?<=1)(?<!1)")}catch{return!1}})(),m={codeRemoveIndent:/^(?: {1,4}| {0,3}\t)/gm,outputLinkReplace:/\\([\[\]])/g,indentCodeCompensation:/^(\s+)(?:```)/,beginningSpace:/^\s+/,endingHash:/#$/,startingSpaceChar:/^ /,endingSpaceChar:/ $/,nonSpaceChar:/[^ ]/,newLineCharGlobal:/\n/g,tabCharGlobal:/\t/g,multipleSpaceGlobal:/\s+/g,blankLine:/^[ \t]*$/,doubleBlankLine:/\n[ \t]*\n[ \t]*$/,blockquoteStart:/^ {0,3}>/,blockquoteSetextReplace:/\n {0,3}((?:=+|-+) *)(?=\n|$)/g,blockquoteSetextReplace2:/^ {0,3}>[ \t]?/gm,listReplaceTabs:/^\t+/,listReplaceNesting:/^ {1,4}(?=( {4})*[^ ])/g,listIsTask:/^\[[ xX]\] /,listReplaceTask:/^\[[ xX]\] +/,anyLine:/\n.*\n/,hrefBrackets:/^<(.*)>$/,tableDelimiter:/[:|]/,tableAlignChars:/^\||\| *$/g,tableRowBlankLine:/\n[ \t]*$/,tableAlignRight:/^ *-+: *$/,tableAlignCenter:/^ *:-+: *$/,tableAlignLeft:/^ *:-+ *$/,startATag:/^<a /i,endATag:/^<\/a>/i,startPreScriptTag:/^<(pre|code|kbd|script)(\s|>)/i,endPreScriptTag:/^<\/(pre|code|kbd|script)(\s|>)/i,startAngleBracket:/^</,endAngleBracket:/>$/,pedanticHrefTitle:/^([^''"]*[^\s])\s+([''"])(.*)\2/,unicodeAlphaNumeric:/[\p{L}\p{N}]/u,escapeTest:/[&<>"'']/,escapeReplace:/[&<>"'']/g,escapeTestNoEncode:/[<>"'']|&(?!(#\d{1,7}|#[Xx][a-fA-F0-9]{1,6}|\w+);)/,escapeReplaceNoEncode:/[<>"'']|&(?!(#\d{1,7}|#[Xx][a-fA-F0-9]{1,6}|\w+);)/g,unescapeTest:/&(#(?:\d+)|(?:#x[0-9A-Fa-f]+)|(?:\w+));?/ig,caret:/(^|[^\[])\^/g,percentDecode:/%25/g,findPipe:/\|/g,splitPipe:/ \|/,slashPipe:/\\\|/g,carriageReturn:/\r\n|\r/g,spaceLine:/^ +$/gm,notSpaceStart:/^\S*/,endingNewline:/\n$/,listItemRegex:l=>new RegExp(`^( {0,3}${l})((?:[	 ][^\\n]*)?(?:\\n|$))`),nextBulletRegex:l=>new RegExp(`^ {0,${Math.min(3,l-1)}}(?:[*+-]|\\d{1,9}[.)])((?:[ 	][^\\n]*)?(?:\\n|$))`),hrRegex:l=>new RegExp(`^ {0,${Math.min(3,l-1)}}((?:- *){3,}|(?:_ *){3,}|(?:\\* *){3,})(?:\\n+|$)`),fencesBeginRegex:l=>new RegExp(`^ {0,${Math.min(3,l-1)}}(?:\`\`\`|~~~)`),headingBeginRegex:l=>new RegExp(`^ {0,${Math.min(3,l-1)}}#`),htmlBeginRegex:l=>new RegExp(`^ {0,${Math.min(3,l-1)}}<(?:[a-z].*>|!--)`,"i")},$e=/^(?:[ \t]*(?:\n|$))+/,_e=/^((?: {4}| {0,3}\t)[^\n]+(?:\n(?:[ \t]*(?:\n|$))*)?)+/,Le=/^ {0,3}(`{3,}(?=[^`\n]*(?:\n|$))|~{3,})([^\n]*)(?:\n|$)(?:|([\s\S]*?)(?:\n|$))(?: {0,3}\1[~`]* *(?=\n|$)|$)/,C=/^ {0,3}((?:-[\t ]*){3,}|(?:_[ \t]*){3,}|(?:\*[ \t]*){3,})(?:\n+|$)/,Me=/^ {0,3}(#{1,6})(?=\s|$)(.*)(?:\n+|$)/,j=/(?:[*+-]|\d{1,9}[.)])/,oe=/^(?!bull |blockCode|fences|blockquote|heading|html|table)((?:.|\n(?!\s*?\n|bull |blockCode|fences|blockquote|heading|html|table))+?)\n {0,3}(=+|-+) *(?:\n+|$)/,ae=d(oe).replace(/bull/g,j).replace(/blockCode/g,/(?: {4}| {0,3}\t)/).replace(/fences/g,/ {0,3}(?:`{3,}|~{3,})/).replace(/blockquote/g,/ {0,3}>/).replace(/heading/g,/ {0,3}#{1,6}/).replace(/html/g,/ {0,3}<[^\n>]+>\n/).replace(/\|table/g,"").getRegex(),ze=d(oe).replace(/bull/g,j).replace(/blockCode/g,/(?: {4}| {0,3}\t)/).replace(/fences/g,/ {0,3}(?:`{3,}|~{3,})/).replace(/blockquote/g,/ {0,3}>/).replace(/heading/g,/ {0,3}#{1,6}/).replace(/html/g,/ {0,3}<[^\n>]+>\n/).replace(/table/g,/ {0,3}\|?(?:[:\- ]*\|)+[\:\- ]*\n/).getRegex(),Q=/^([^\n]+(?:\n(?!hr|heading|lheading|blockquote|fences|list|html|table| +\n)[^\n]+)*)/,Ae=/^[^\n]+/,U=/(?!\s*\])(?:\\[\s\S]|[^\[\]\\])+/,Ee=d(/^ {0,3}\[(label)\]: *(?:\n[ \t]*)?([^<\s][^\s]*|<.*?>)(?:(?: +(?:\n[ \t]*)?| *\n[ \t]*)(title))? *(?:\n+|$)/).replace("label",U).replace("title",/(?:"(?:\\"?|[^"\\])*"|''[^''\n]*(?:\n[^''\n]+)*\n?''|\([^()]*\))/).getRegex(),Ie=d(/^( {0,3}bull)([ \t][^\n]+?)?(?:\n|$)/).replace(/bull/g,j).getRegex(),v="address|article|aside|base|basefont|blockquote|body|caption|center|col|colgroup|dd|details|dialog|dir|div|dl|dt|fieldset|figcaption|figure|footer|form|frame|frameset|h[1-6]|head|header|hr|html|iframe|legend|li|link|main|menu|menuitem|meta|nav|noframes|ol|optgroup|option|p|param|search|section|summary|table|tbody|td|tfoot|th|thead|title|tr|track|ul",K=/<!--(?:-?>|[\s\S]*?(?:-->|$))/,Ce=d("^ {0,3}(?:<(script|pre|style|textarea)[\\s>][\\s\\S]*?(?:</\\1>[^\\n]*\\n+|$)|comment[^\\n]*(\\n+|$)|<\\?[\\s\\S]*?(?:\\?>\\n*|$)|<![A-Z][\\s\\S]*?(?:>\\n*|$)|<!\\[CDATA\\[[\\s\\S]*?(?:\\]\\]>\\n*|$)|</?(tag)(?: +|\\n|/?>)[\\s\\S]*?(?:(?:\\n[ 	]*)+\\n|$)|<(?!script|pre|style|textarea)([a-z][\\w-]*)(?:attribute)*? */?>(?=[ \\t]*(?:\\n|$))[\\s\\S]*?(?:(?:\\n[ 	]*)+\\n|$)|</(?!script|pre|style|textarea)[a-z][\\w-]*\\s*>(?=[ \\t]*(?:\\n|$))[\\s\\S]*?(?:(?:\\n[ 	]*)+\\n|$))","i").replace("comment",K).replace("tag",v).replace("attribute",/ +[a-zA-Z:_][\w.:-]*(?: *= *"[^"\n]*"| *= *''[^''\n]*''| *= *[^\s"''=<>`]+)?/).getRegex(),le=d(Q).replace("hr",C).replace("heading"," {0,3}#{1,6}(?:\\s|$)").replace("|lheading","").replace("|table","").replace("blockquote"," {0,3}>").replace("fences"," {0,3}(?:`{3,}(?=[^`\\n]*\\n)|~{3,})[^\\n]*\\n").replace("list"," {0,3}(?:[*+-]|1[.)]) ").replace("html","</?(?:tag)(?: +|\\n|/?>)|<(?:script|pre|style|textarea|!--)").replace("tag",v).getRegex(),Be=d(/^( {0,3}> ?(paragraph|[^\n]*)(?:\n|$))+/).replace("paragraph",le).getRegex(),W={blockquote:Be,code:_e,def:Ee,fences:Le,heading:Me,hr:C,html:Ce,lheading:ae,list:Ie,newline:$e,paragraph:le,table:I,text:Ae},se=d("^ *([^\\n ].*)\\n {0,3}((?:\\| *)?:?-+:? *(?:\\| *:?-+:? *)*(?:\\| *)?)(?:\\n((?:(?! *\\n|hr|heading|blockquote|code|fences|list|html).*(?:\\n|$))*)\\n*|$)").replace("hr",C).replace("heading"," {0,3}#{1,6}(?:\\s|$)").replace("blockquote"," {0,3}>").replace("code","(?: {4}| {0,3}	)[^\\n]").replace("fences"," {0,3}(?:`{3,}(?=[^`\\n]*\\n)|~{3,})[^\\n]*\\n").replace("list"," {0,3}(?:[*+-]|1[.)]) ").replace("html","</?(?:tag)(?: +|\\n|/?>)|<(?:script|pre|style|textarea|!--)").replace("tag",v).getRegex(),qe={...W,lheading:ze,table:se,paragraph:d(Q).replace("hr",C).replace("heading"," {0,3}#{1,6}(?:\\s|$)").replace("|lheading","").replace("table",se).replace("blockquote"," {0,3}>").replace("fences"," {0,3}(?:`{3,}(?=[^`\\n]*\\n)|~{3,})[^\\n]*\\n").replace("list"," {0,3}(?:[*+-]|1[.)]) ").replace("html","</?(?:tag)(?: +|\\n|/?>)|<(?:script|pre|style|textarea|!--)").replace("tag",v).getRegex()},ve={...W,html:d(`^ *(?:comment *(?:\\n|\\s*$)|<(tag)[\\s\\S]+?</\\1> *(?:\\n{2,}|\\s*$)|<tag(?:"[^"]*"|''[^'']*''|\\s[^''"/>\\s]*)*?/?> *(?:\\n{2,}|\\s*$))`).replace("comment",K).replace(/tag/g,"(?!(?:a|em|strong|small|s|cite|q|dfn|abbr|data|time|code|var|samp|kbd|sub|sup|i|b|u|mark|ruby|rt|rp|bdi|bdo|span|br|wbr|ins|del|img)\\b)\\w+(?!:|[^\\w\\s@]*@)\\b").getRegex(),def:/^ *\[([^\]]+)\]: *<?([^\s>]+)>?(?: +(["(][^\n]+[")]))? *(?:\n+|$)/,heading:/^(#{1,6})(.*)(?:\n+|$)/,fences:I,lheading:/^(.+?)\n {0,3}(=+|-+) *(?:\n+|$)/,paragraph:d(Q).replace("hr",C).replace("heading",` *#{1,6} *[^
]`).replace("lheading",ae).replace("|table","").replace("blockquote"," {0,3}>").replace("|fences","").replace("|list","").replace("|html","").replace("|tag","").getRegex()},De=/^\\([!"#$%&''()*+,\-./:;<=>?@\[\]\\^_`{|}~])/,He=/^(`+)([^`]|[^`][\s\S]*?[^`])\1(?!`)/,ue=/^( {2,}|\\)\n(?!\s*$)/,Ze=/^(`+|[^`])(?:(?= {2,}\n)|[\s\S]*?(?:(?=[\\<!\[`*_]|\b_|$)|[^ ](?= {2,}\n)))/,D=/[\p{P}\p{S}]/u,X=/[\s\p{P}\p{S}]/u,pe=/[^\s\p{P}\p{S}]/u,Ge=d(/^((?![*_])punctSpace)/,"u").replace(/punctSpace/g,X).getRegex(),ce=/(?!~)[\p{P}\p{S}]/u,Ne=/(?!~)[\s\p{P}\p{S}]/u,Fe=/(?:[^\s\p{P}\p{S}]|~)/u,je=d(/link|precode-code|html/,"g").replace("link",/\[(?:[^\[\]`]|(?<a>`+)[^`]+\k<a>(?!`))*?\]\((?:\\[\s\S]|[^\\\(\)]|\((?:\\[\s\S]|[^\\\(\)])*\))*\)/).replace("precode-",Se?"(?<!`)()":"(^^|[^`])").replace("code",/(?<b>`+)[^`]+\k<b>(?!`)/).replace("html",/<(?! )[^<>]*?>/).getRegex(),he=/^(?:\*+(?:((?!\*)punct)|[^\s*]))|^_+(?:((?!_)punct)|([^\s_]))/,Qe=d(he,"u").replace(/punct/g,D).getRegex(),Ue=d(he,"u").replace(/punct/g,ce).getRegex(),de="^[^_*]*?__[^_*]*?\\*[^_*]*?(?=__)|[^*]+(?=[^*])|(?!\\*)punct(\\*+)(?=[\\s]|$)|notPunctSpace(\\*+)(?!\\*)(?=punctSpace|$)|(?!\\*)punctSpace(\\*+)(?=notPunctSpace)|[\\s](\\*+)(?!\\*)(?=punct)|(?!\\*)punct(\\*+)(?!\\*)(?=punct)|notPunctSpace(\\*+)(?=notPunctSpace)",Ke=d(de,"gu").replace(/notPunctSpace/g,pe).replace(/punctSpace/g,X).replace(/punct/g,D).getRegex(),We=d(de,"gu").replace(/notPunctSpace/g,Fe).replace(/punctSpace/g,Ne).replace(/punct/g,ce).getRegex(),Xe=d("^[^_*]*?\\*\\*[^_*]*?_[^_*]*?(?=\\*\\*)|[^_]+(?=[^_])|(?!_)punct(_+)(?=[\\s]|$)|notPunctSpace(_+)(?!_)(?=punctSpace|$)|(?!_)punctSpace(_+)(?=notPunctSpace)|[\\s](_+)(?!_)(?=punct)|(?!_)punct(_+)(?!_)(?=punct)","gu").replace(/notPunctSpace/g,pe).replace(/punctSpace/g,X).replace(/punct/g,D).getRegex(),Je=d(/\\(punct)/,"gu").replace(/punct/g,D).getRegex(),Ve=d(/^<(scheme:[^\s\x00-\x1f<>]*|email)>/).replace("scheme",/[a-zA-Z][a-zA-Z0-9+.-]{1,31}/).replace("email",/[a-zA-Z0-9.!#$%&''*+/=?^_`{|}~-]+(@)[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)+(?![-_])/).getRegex(),Ye=d(K).replace("(?:-->|$)","-->").getRegex(),et=d("^comment|^</[a-zA-Z][\\w:-]*\\s*>|^<[a-zA-Z][\\w-]*(?:attribute)*?\\s*/?>|^<\\?[\\s\\S]*?\\?>|^<![a-zA-Z]+\\s[\\s\\S]*?>|^<!\\[CDATA\\[[\\s\\S]*?\\]\\]>").replace("comment",Ye).replace("attribute",/\s+[a-zA-Z:_][\w.:-]*(?:\s*=\s*"[^"]*"|\s*=\s*''[^'']*''|\s*=\s*[^\s"''=<>`]+)?/).getRegex(),q=/(?:\[(?:\\[\s\S]|[^\[\]\\])*\]|\\[\s\S]|`+[^`]*?`+(?!`)|[^\[\]\\`])*?/,tt=d(/^!?\[(label)\]\(\s*(href)(?:(?:[ \t]*(?:\n[ \t]*)?)(title))?\s*\)/).replace("label",q).replace("href",/<(?:\\.|[^\n<>\\])+>|[^ \t\n\x00-\x1f]*/).replace("title",/"(?:\\"?|[^"\\])*"|''(?:\\''?|[^''\\])*''|\((?:\\\)?|[^)\\])*\)/).getRegex(),ke=d(/^!?\[(label)\]\[(ref)\]/).replace("label",q).replace("ref",U).getRegex(),ge=d(/^!?\[(ref)\](?:\[\])?/).replace("ref",U).getRegex(),nt=d("reflink|nolink(?!\\()","g").replace("reflink",ke).replace("nolink",ge).getRegex(),ie=/[hH][tT][tT][pP][sS]?|[fF][tT][pP]/,J={_backpedal:I,anyPunctuation:Je,autolink:Ve,blockSkip:je,br:ue,code:He,del:I,emStrongLDelim:Qe,emStrongRDelimAst:Ke,emStrongRDelimUnd:Xe,escape:De,link:tt,nolink:ge,punctuation:Ge,reflink:ke,reflinkSearch:nt,tag:et,text:Ze,url:I},rt={...J,link:d(/^!?\[(label)\]\((.*?)\)/).replace("label",q).getRegex(),reflink:d(/^!?\[(label)\]\s*\[([^\]]*)\]/).replace("label",q).getRegex()},F={...J,emStrongRDelimAst:We,emStrongLDelim:Ue,url:d(/^((?:protocol):\/\/|www\.)(?:[a-zA-Z0-9\-]+\.?)+[^\s<]*|^email/).replace("protocol",ie).replace("email",/[A-Za-z0-9._+-]+(@)[a-zA-Z0-9-_]+(?:\.[a-zA-Z0-9-_]*[a-zA-Z0-9])+(?![-_])/).getRegex(),_backpedal:/(?:[^?!.,:;*_''"~()&]+|\([^)]*\)|&(?![a-zA-Z0-9]+;$)|[?!.,:;*_''"~)]+(?!$))+/,del:/^(~~?)(?=[^\s~])((?:\\[\s\S]|[^\\])*?(?:\\[\s\S]|[^\s~\\]))\1(?=[^~]|$)/,text:d(/^([`~]+|[^`~])(?:(?= {2,}\n)|(?=[a-zA-Z0-9.!#$%&''*+\/=?_`{\|}~-]+@)|[\s\S]*?(?:(?=[\\<!\[`*~_]|\b_|protocol:\/\/|www\.|$)|[^ ](?= {2,}\n)|[^a-zA-Z0-9.!#$%&''*+\/=?_`{\|}~-](?=[a-zA-Z0-9.!#$%&''*+\/=?_`{\|}~-]+@)))/).replace("protocol",ie).getRegex()},st={...F,br:d(ue).replace("{2,}","*").getRegex(),text:d(F.text).replace("\\b_","\\b_| {2,}\\n").replace(/\{2,\}/g,"*").getRegex()},B={normal:W,gfm:qe,pedantic:ve},M={normal:J,gfm:F,breaks:st,pedantic:rt};var it={"&":"&amp;","<":"&lt;",">":"&gt;",''"'':"&quot;","''":"&#39;"},fe=l=>it[l];function w(l,e){if(e){if(m.escapeTest.test(l))return l.replace(m.escapeReplace,fe)}else if(m.escapeTestNoEncode.test(l))return l.replace(m.escapeReplaceNoEncode,fe);return l}function V(l){try{l=encodeURI(l).replace(m.percentDecode,"%")}catch{return null}return l}function Y(l,e){let t=l.replace(m.findPipe,(i,s,a)=>{let o=!1,p=s;for(;--p>=0&&a[p]==="\\";)o=!o;return o?"|":" |"}),n=t.split(m.splitPipe),r=0;if(n[0].trim()||n.shift(),n.length>0&&!n.at(-1)?.trim()&&n.pop(),e)if(n.length>e)n.splice(e);else for(;n.length<e;)n.push("");for(;r<n.length;r++)n[r]=n[r].trim().replace(m.slashPipe,"|");return n}function z(l,e,t){let n=l.length;if(n===0)return"";let r=0;for(;r<n;){let i=l.charAt(n-r-1);if(i===e&&!t)r++;else if(i!==e&&t)r++;else break}return l.slice(0,n-r)}function me(l,e){if(l.indexOf(e[1])===-1)return-1;let t=0;for(let n=0;n<l.length;n++)if(l[n]==="\\")n++;else if(l[n]===e[0])t++;else if(l[n]===e[1]&&(t--,t<0))return n;return t>0?-2:-1}function xe(l,e,t,n,r){let i=e.href,s=e.title||null,a=l[1].replace(r.other.outputLinkReplace,"$1");n.state.inLink=!0;let o={type:l[0].charAt(0)==="!"?"image":"link",raw:t,href:i,title:s,text:a,tokens:n.inlineTokens(a)};return n.state.inLink=!1,o}function ot(l,e,t){let n=l.match(t.other.indentCodeCompensation);if(n===null)return e;let r=n[1];return e.split(`
`).map(i=>{let s=i.match(t.other.beginningSpace);if(s===null)return i;let[a]=s;return a.length>=r.length?i.slice(r.length):i}).join(`
`)}var y=class{options;rules;lexer;constructor(e){this.options=e||T}space(e){let t=this.rules.block.newline.exec(e);if(t&&t[0].length>0)return{type:"space",raw:t[0]}}code(e){let t=this.rules.block.code.exec(e);if(t){let n=t[0].replace(this.rules.other.codeRemoveIndent,"");return{type:"code",raw:t[0],codeBlockStyle:"indented",text:this.options.pedantic?n:z(n,`
`)}}}fences(e){let t=this.rules.block.fences.exec(e);if(t){let n=t[0],r=ot(n,t[3]||"",this.rules);return{type:"code",raw:n,lang:t[2]?t[2].trim().replace(this.rules.inline.anyPunctuation,"$1"):t[2],text:r}}}heading(e){let t=this.rules.block.heading.exec(e);if(t){let n=t[2].trim();if(this.rules.other.endingHash.test(n)){let r=z(n,"#");(this.options.pedantic||!r||this.rules.other.endingSpaceChar.test(r))&&(n=r.trim())}return{type:"heading",raw:t[0],depth:t[1].length,text:n,tokens:this.lexer.inline(n)}}}hr(e){let t=this.rules.block.hr.exec(e);if(t)return{type:"hr",raw:z(t[0],`
`)}}blockquote(e){let t=this.rules.block.blockquote.exec(e);if(t){let n=z(t[0],`
`).split(`
`),r="",i="",s=[];for(;n.length>0;){let a=!1,o=[],p;for(p=0;p<n.length;p++)if(this.rules.other.blockquoteStart.test(n[p]))o.push(n[p]),a=!0;else if(!a)o.push(n[p]);else break;n=n.slice(p);let u=o.join(`
`),c=u.replace(this.rules.other.blockquoteSetextReplace,`
    $1`).replace(this.rules.other.blockquoteSetextReplace2,"");r=r?`${r}
${u}`:u,i=i?`${i}
${c}`:c;let g=this.lexer.state.top;if(this.lexer.state.top=!0,this.lexer.blockTokens(c,s,!0),this.lexer.state.top=g,n.length===0)break;let h=s.at(-1);if(h?.type==="code")break;if(h?.type==="blockquote"){let R=h,f=R.raw+`
`+n.join(`
`),O=this.blockquote(f);s[s.length-1]=O,r=r.substring(0,r.length-R.raw.length)+O.raw,i=i.substring(0,i.length-R.text.length)+O.text;break}else if(h?.type==="list"){let R=h,f=R.raw+`
`+n.join(`
`),O=this.list(f);s[s.length-1]=O,r=r.substring(0,r.length-h.raw.length)+O.raw,i=i.substring(0,i.length-R.raw.length)+O.raw,n=f.substring(s.at(-1).raw.length).split(`
`);continue}}return{type:"blockquote",raw:r,tokens:s,text:i}}}list(e){let t=this.rules.block.list.exec(e);if(t){let n=t[1].trim(),r=n.length>1,i={type:"list",raw:"",ordered:r,start:r?+n.slice(0,-1):"",loose:!1,items:[]};n=r?`\\d{1,9}\\${n.slice(-1)}`:`\\${n}`,this.options.pedantic&&(n=r?n:"[*+-]");let s=this.rules.other.listItemRegex(n),a=!1;for(;e;){let p=!1,u="",c="";if(!(t=s.exec(e))||this.rules.block.hr.test(e))break;u=t[0],e=e.substring(u.length);let g=t[2].split(`
`,1)[0].replace(this.rules.other.listReplaceTabs,H=>" ".repeat(3*H.length)),h=e.split(`
`,1)[0],R=!g.trim(),f=0;if(this.options.pedantic?(f=2,c=g.trimStart()):R?f=t[1].length+1:(f=t[2].search(this.rules.other.nonSpaceChar),f=f>4?1:f,c=g.slice(f),f+=t[1].length),R&&this.rules.other.blankLine.test(h)&&(u+=h+`
`,e=e.substring(h.length+1),p=!0),!p){let H=this.rules.other.nextBulletRegex(f),te=this.rules.other.hrRegex(f),ne=this.rules.other.fencesBeginRegex(f),re=this.rules.other.headingBeginRegex(f),be=this.rules.other.htmlBeginRegex(f);for(;e;){let Z=e.split(`
`,1)[0],E;if(h=Z,this.options.pedantic?(h=h.replace(this.rules.other.listReplaceNesting,"  "),E=h):E=h.replace(this.rules.other.tabCharGlobal,"    "),ne.test(h)||re.test(h)||be.test(h)||H.test(h)||te.test(h))break;if(E.search(this.rules.other.nonSpaceChar)>=f||!h.trim())c+=`
`+E.slice(f);else{if(R||g.replace(this.rules.other.tabCharGlobal,"    ").search(this.rules.other.nonSpaceChar)>=4||ne.test(g)||re.test(g)||te.test(g))break;c+=`
`+h}!R&&!h.trim()&&(R=!0),u+=Z+`
`,e=e.substring(Z.length+1),g=E.slice(f)}}i.loose||(a?i.loose=!0:this.rules.other.doubleBlankLine.test(u)&&(a=!0));let O=null,ee;this.options.gfm&&(O=this.rules.other.listIsTask.exec(c),O&&(ee=O[0]!=="[ ] ",c=c.replace(this.rules.other.listReplaceTask,""))),i.items.push({type:"list_item",raw:u,task:!!O,checked:ee,loose:!1,text:c,tokens:[]}),i.raw+=u}let o=i.items.at(-1);if(o)o.raw=o.raw.trimEnd(),o.text=o.text.trimEnd();else return;i.raw=i.raw.trimEnd();for(let p=0;p<i.items.length;p++)if(this.lexer.state.top=!1,i.items[p].tokens=this.lexer.blockTokens(i.items[p].text,[]),!i.loose){let u=i.items[p].tokens.filter(g=>g.type==="space"),c=u.length>0&&u.some(g=>this.rules.other.anyLine.test(g.raw));i.loose=c}if(i.loose)for(let p=0;p<i.items.length;p++)i.items[p].loose=!0;return i}}html(e){let t=this.rules.block.html.exec(e);if(t)return{type:"html",block:!0,raw:t[0],pre:t[1]==="pre"||t[1]==="script"||t[1]==="style",text:t[0]}}def(e){let t=this.rules.block.def.exec(e);if(t){let n=t[1].toLowerCase().replace(this.rules.other.multipleSpaceGlobal," "),r=t[2]?t[2].replace(this.rules.other.hrefBrackets,"$1").replace(this.rules.inline.anyPunctuation,"$1"):"",i=t[3]?t[3].substring(1,t[3].length-1).replace(this.rules.inline.anyPunctuation,"$1"):t[3];return{type:"def",tag:n,raw:t[0],href:r,title:i}}}table(e){let t=this.rules.block.table.exec(e);if(!t||!this.rules.other.tableDelimiter.test(t[2]))return;let n=Y(t[1]),r=t[2].replace(this.rules.other.tableAlignChars,"").split("|"),i=t[3]?.trim()?t[3].replace(this.rules.other.tableRowBlankLine,"").split(`
`):[],s={type:"table",raw:t[0],header:[],align:[],rows:[]};if(n.length===r.length){for(let a of r)this.rules.other.tableAlignRight.test(a)?s.align.push("right"):this.rules.other.tableAlignCenter.test(a)?s.align.push("center"):this.rules.other.tableAlignLeft.test(a)?s.align.push("left"):s.align.push(null);for(let a=0;a<n.length;a++)s.header.push({text:n[a],tokens:this.lexer.inline(n[a]),header:!0,align:s.align[a]});for(let a of i)s.rows.push(Y(a,s.header.length).map((o,p)=>({text:o,tokens:this.lexer.inline(o),header:!1,align:s.align[p]})));return s}}lheading(e){let t=this.rules.block.lheading.exec(e);if(t)return{type:"heading",raw:t[0],depth:t[2].charAt(0)==="="?1:2,text:t[1],tokens:this.lexer.inline(t[1])}}paragraph(e){let t=this.rules.block.paragraph.exec(e);if(t){let n=t[1].charAt(t[1].length-1)===`
`?t[1].slice(0,-1):t[1];return{type:"paragraph",raw:t[0],text:n,tokens:this.lexer.inline(n)}}}text(e){let t=this.rules.block.text.exec(e);if(t)return{type:"text",raw:t[0],text:t[0],tokens:this.lexer.inline(t[0])}}escape(e){let t=this.rules.inline.escape.exec(e);if(t)return{type:"escape",raw:t[0],text:t[1]}}tag(e){let t=this.rules.inline.tag.exec(e);if(t)return!this.lexer.state.inLink&&this.rules.other.startATag.test(t[0])?this.lexer.state.inLink=!0:this.lexer.state.inLink&&this.rules.other.endATag.test(t[0])&&(this.lexer.state.inLink=!1),!this.lexer.state.inRawBlock&&this.rules.other.startPreScriptTag.test(t[0])?this.lexer.state.inRawBlock=!0:this.lexer.state.inRawBlock&&this.rules.other.endPreScriptTag.test(t[0])&&(this.lexer.state.inRawBlock=!1),{type:"html",raw:t[0],inLink:this.lexer.state.inLink,inRawBlock:this.lexer.state.inRawBlock,block:!1,text:t[0]}}link(e){let t=this.rules.inline.link.exec(e);if(t){let n=t[2].trim();if(!this.options.pedantic&&this.rules.other.startAngleBracket.test(n)){if(!this.rules.other.endAngleBracket.test(n))return;let s=z(n.slice(0,-1),"\\");if((n.length-s.length)%2===0)return}else{let s=me(t[2],"()");if(s===-2)return;if(s>-1){let o=(t[0].indexOf("!")===0?5:4)+t[1].length+s;t[2]=t[2].substring(0,s),t[0]=t[0].substring(0,o).trim(),t[3]=""}}let r=t[2],i="";if(this.options.pedantic){let s=this.rules.other.pedanticHrefTitle.exec(r);s&&(r=s[1],i=s[3])}else i=t[3]?t[3].slice(1,-1):"";return r=r.trim(),this.rules.other.startAngleBracket.test(r)&&(this.options.pedantic&&!this.rules.other.endAngleBracket.test(n)?r=r.slice(1):r=r.slice(1,-1)),xe(t,{href:r&&r.replace(this.rules.inline.anyPunctuation,"$1"),title:i&&i.replace(this.rules.inline.anyPunctuation,"$1")},t[0],this.lexer,this.rules)}}reflink(e,t){let n;if((n=this.rules.inline.reflink.exec(e))||(n=this.rules.inline.nolink.exec(e))){let r=(n[2]||n[1]).replace(this.rules.other.multipleSpaceGlobal," "),i=t[r.toLowerCase()];if(!i){let s=n[0].charAt(0);return{type:"text",raw:s,text:s}}return xe(n,i,n[0],this.lexer,this.rules)}}emStrong(e,t,n=""){let r=this.rules.inline.emStrongLDelim.exec(e);if(!r||r[3]&&n.match(this.rules.other.unicodeAlphaNumeric))return;if(!(r[1]||r[2]||"")||!n||this.rules.inline.punctuation.exec(n)){let s=[...r[0]].length-1,a,o,p=s,u=0,c=r[0][0]==="*"?this.rules.inline.emStrongRDelimAst:this.rules.inline.emStrongRDelimUnd;for(c.lastIndex=0,t=t.slice(-1*e.length+s);(r=c.exec(t))!=null;){if(a=r[1]||r[2]||r[3]||r[4]||r[5]||r[6],!a)continue;if(o=[...a].length,r[3]||r[4]){p+=o;continue}else if((r[5]||r[6])&&s%3&&!((s+o)%3)){u+=o;continue}if(p-=o,p>0)continue;o=Math.min(o,o+p+u);let g=[...r[0]][0].length,h=e.slice(0,s+r.index+g+o);if(Math.min(s,o)%2){let f=h.slice(1,-1);return{type:"em",raw:h,text:f,tokens:this.lexer.inlineTokens(f)}}let R=h.slice(2,-2);return{type:"strong",raw:h,text:R,tokens:this.lexer.inlineTokens(R)}}}}codespan(e){let t=this.rules.inline.code.exec(e);if(t){let n=t[2].replace(this.rules.other.newLineCharGlobal," "),r=this.rules.other.nonSpaceChar.test(n),i=this.rules.other.startingSpaceChar.test(n)&&this.rules.other.endingSpaceChar.test(n);return r&&i&&(n=n.substring(1,n.length-1)),{type:"codespan",raw:t[0],text:n}}}br(e){let t=this.rules.inline.br.exec(e);if(t)return{type:"br",raw:t[0]}}del(e){let t=this.rules.inline.del.exec(e);if(t)return{type:"del",raw:t[0],text:t[2],tokens:this.lexer.inlineTokens(t[2])}}autolink(e){let t=this.rules.inline.autolink.exec(e);if(t){let n,r;return t[2]==="@"?(n=t[1],r="mailto:"+n):(n=t[1],r=n),{type:"link",raw:t[0],text:n,href:r,tokens:[{type:"text",raw:n,text:n}]}}}url(e){let t;if(t=this.rules.inline.url.exec(e)){let n,r;if(t[2]==="@")n=t[0],r="mailto:"+n;else{let i;do i=t[0],t[0]=this.rules.inline._backpedal.exec(t[0])?.[0]??"";while(i!==t[0]);n=t[0],t[1]==="www."?r="http://"+t[0]:r=t[0]}return{type:"link",raw:t[0],text:n,href:r,tokens:[{type:"text",raw:n,text:n}]}}}inlineText(e){let t=this.rules.inline.text.exec(e);if(t){let n=this.lexer.state.inRawBlock;return{type:"text",raw:t[0],text:t[0],escaped:n}}}};var x=class l{tokens;options;state;tokenizer;inlineQueue;constructor(e){this.tokens=[],this.tokens.links=Object.create(null),this.options=e||T,this.options.tokenizer=this.options.tokenizer||new y,this.tokenizer=this.options.tokenizer,this.tokenizer.options=this.options,this.tokenizer.lexer=this,this.inlineQueue=[],this.state={inLink:!1,inRawBlock:!1,top:!0};let t={other:m,block:B.normal,inline:M.normal};this.options.pedantic?(t.block=B.pedantic,t.inline=M.pedantic):this.options.gfm&&(t.block=B.gfm,this.options.breaks?t.inline=M.breaks:t.inline=M.gfm),this.tokenizer.rules=t}static get rules(){return{block:B,inline:M}}static lex(e,t){return new l(t).lex(e)}static lexInline(e,t){return new l(t).inlineTokens(e)}lex(e){e=e.replace(m.carriageReturn,`
`),this.blockTokens(e,this.tokens);for(let t=0;t<this.inlineQueue.length;t++){let n=this.inlineQueue[t];this.inlineTokens(n.src,n.tokens)}return this.inlineQueue=[],this.tokens}blockTokens(e,t=[],n=!1){for(this.options.pedantic&&(e=e.replace(m.tabCharGlobal,"    ").replace(m.spaceLine,""));e;){let r;if(this.options.extensions?.block?.some(s=>(r=s.call({lexer:this},e,t))?(e=e.substring(r.raw.length),t.push(r),!0):!1))continue;if(r=this.tokenizer.space(e)){e=e.substring(r.raw.length);let s=t.at(-1);r.raw.length===1&&s!==void 0?s.raw+=`
`:t.push(r);continue}if(r=this.tokenizer.code(e)){e=e.substring(r.raw.length);let s=t.at(-1);s?.type==="paragraph"||s?.type==="text"?(s.raw+=(s.raw.endsWith(`
`)?"":`
`)+r.raw,s.text+=`
`+r.text,this.inlineQueue.at(-1).src=s.text):t.push(r);continue}if(r=this.tokenizer.fences(e)){e=e.substring(r.raw.length),t.push(r);continue}if(r=this.tokenizer.heading(e)){e=e.substring(r.raw.length),t.push(r);continue}if(r=this.tokenizer.hr(e)){e=e.substring(r.raw.length),t.push(r);continue}if(r=this.tokenizer.blockquote(e)){e=e.substring(r.raw.length),t.push(r);continue}if(r=this.tokenizer.list(e)){e=e.substring(r.raw.length),t.push(r);continue}if(r=this.tokenizer.html(e)){e=e.substring(r.raw.length),t.push(r);continue}if(r=this.tokenizer.def(e)){e=e.substring(r.raw.length);let s=t.at(-1);s?.type==="paragraph"||s?.type==="text"?(s.raw+=(s.raw.endsWith(`
`)?"":`
`)+r.raw,s.text+=`
`+r.raw,this.inlineQueue.at(-1).src=s.text):this.tokens.links[r.tag]||(this.tokens.links[r.tag]={href:r.href,title:r.title},t.push(r));continue}if(r=this.tokenizer.table(e)){e=e.substring(r.raw.length),t.push(r);continue}if(r=this.tokenizer.lheading(e)){e=e.substring(r.raw.length),t.push(r);continue}let i=e;if(this.options.extensions?.startBlock){let s=1/0,a=e.slice(1),o;this.options.extensions.startBlock.forEach(p=>{o=p.call({lexer:this},a),typeof o=="number"&&o>=0&&(s=Math.min(s,o))}),s<1/0&&s>=0&&(i=e.substring(0,s+1))}if(this.state.top&&(r=this.tokenizer.paragraph(i))){let s=t.at(-1);n&&s?.type==="paragraph"?(s.raw+=(s.raw.endsWith(`
`)?"":`
`)+r.raw,s.text+=`
`+r.text,this.inlineQueue.pop(),this.inlineQueue.at(-1).src=s.text):t.push(r),n=i.length!==e.length,e=e.substring(r.raw.length);continue}if(r=this.tokenizer.text(e)){e=e.substring(r.raw.length);let s=t.at(-1);s?.type==="text"?(s.raw+=(s.raw.endsWith(`
`)?"":`
`)+r.raw,s.text+=`
`+r.text,this.inlineQueue.pop(),this.inlineQueue.at(-1).src=s.text):t.push(r);continue}if(e){let s="Infinite loop on byte: "+e.charCodeAt(0);if(this.options.silent){console.error(s);break}else throw new Error(s)}}return this.state.top=!0,t}inline(e,t=[]){return this.inlineQueue.push({src:e,tokens:t}),t}inlineTokens(e,t=[]){let n=e,r=null;if(this.tokens.links){let o=Object.keys(this.tokens.links);if(o.length>0)for(;(r=this.tokenizer.rules.inline.reflinkSearch.exec(n))!=null;)o.includes(r[0].slice(r[0].lastIndexOf("[")+1,-1))&&(n=n.slice(0,r.index)+"["+"a".repeat(r[0].length-2)+"]"+n.slice(this.tokenizer.rules.inline.reflinkSearch.lastIndex))}for(;(r=this.tokenizer.rules.inline.anyPunctuation.exec(n))!=null;)n=n.slice(0,r.index)+"++"+n.slice(this.tokenizer.rules.inline.anyPunctuation.lastIndex);let i;for(;(r=this.tokenizer.rules.inline.blockSkip.exec(n))!=null;)i=r[2]?r[2].length:0,n=n.slice(0,r.index+i)+"["+"a".repeat(r[0].length-i-2)+"]"+n.slice(this.tokenizer.rules.inline.blockSkip.lastIndex);n=this.options.hooks?.emStrongMask?.call({lexer:this},n)??n;let s=!1,a="";for(;e;){s||(a=""),s=!1;let o;if(this.options.extensions?.inline?.some(u=>(o=u.call({lexer:this},e,t))?(e=e.substring(o.raw.length),t.push(o),!0):!1))continue;if(o=this.tokenizer.escape(e)){e=e.substring(o.raw.length),t.push(o);continue}if(o=this.tokenizer.tag(e)){e=e.substring(o.raw.length),t.push(o);continue}if(o=this.tokenizer.link(e)){e=e.substring(o.raw.length),t.push(o);continue}if(o=this.tokenizer.reflink(e,this.tokens.links)){e=e.substring(o.raw.length);let u=t.at(-1);o.type==="text"&&u?.type==="text"?(u.raw+=o.raw,u.text+=o.text):t.push(o);continue}if(o=this.tokenizer.emStrong(e,n,a)){e=e.substring(o.raw.length),t.push(o);continue}if(o=this.tokenizer.codespan(e)){e=e.substring(o.raw.length),t.push(o);continue}if(o=this.tokenizer.br(e)){e=e.substring(o.raw.length),t.push(o);continue}if(o=this.tokenizer.del(e)){e=e.substring(o.raw.length),t.push(o);continue}if(o=this.tokenizer.autolink(e)){e=e.substring(o.raw.length),t.push(o);continue}if(!this.state.inLink&&(o=this.tokenizer.url(e))){e=e.substring(o.raw.length),t.push(o);continue}let p=e;if(this.options.extensions?.startInline){let u=1/0,c=e.slice(1),g;this.options.extensions.startInline.forEach(h=>{g=h.call({lexer:this},c),typeof g=="number"&&g>=0&&(u=Math.min(u,g))}),u<1/0&&u>=0&&(p=e.substring(0,u+1))}if(o=this.tokenizer.inlineText(p)){e=e.substring(o.raw.length),o.raw.slice(-1)!=="_"&&(a=o.raw.slice(-1)),s=!0;let u=t.at(-1);u?.type==="text"?(u.raw+=o.raw,u.text+=o.text):t.push(o);continue}if(e){let u="Infinite loop on byte: "+e.charCodeAt(0);if(this.options.silent){console.error(u);break}else throw new Error(u)}}return t}};var P=class{options;parser;constructor(e){this.options=e||T}space(e){return""}code({text:e,lang:t,escaped:n}){let r=(t||"").match(m.notSpaceStart)?.[0],i=e.replace(m.endingNewline,"")+`
`;return r?''<pre><code class="language-''+w(r)+''">''+(n?i:w(i,!0))+`</code></pre>
`:"<pre><code>"+(n?i:w(i,!0))+`</code></pre>
`}blockquote({tokens:e}){return`<blockquote>
${this.parser.parse(e)}</blockquote>
`}html({text:e}){return e}def(e){return""}heading({tokens:e,depth:t}){return`<h${t}>${this.parser.parseInline(e)}</h${t}>
`}hr(e){return`<hr>
`}list(e){let t=e.ordered,n=e.start,r="";for(let a=0;a<e.items.length;a++){let o=e.items[a];r+=this.listitem(o)}let i=t?"ol":"ul",s=t&&n!==1?'' start="''+n+''"'':"";return"<"+i+s+`>
`+r+"</"+i+`>
`}listitem(e){let t="";if(e.task){let n=this.checkbox({checked:!!e.checked});e.loose?e.tokens[0]?.type==="paragraph"?(e.tokens[0].text=n+" "+e.tokens[0].text,e.tokens[0].tokens&&e.tokens[0].tokens.length>0&&e.tokens[0].tokens[0].type==="text"&&(e.tokens[0].tokens[0].text=n+" "+w(e.tokens[0].tokens[0].text),e.tokens[0].tokens[0].escaped=!0)):e.tokens.unshift({type:"text",raw:n+" ",text:n+" ",escaped:!0}):t+=n+" "}return t+=this.parser.parse(e.tokens,!!e.loose),`<li>${t}</li>
`}checkbox({checked:e}){return"<input "+(e?''checked="" '':"")+''disabled="" type="checkbox">''}paragraph({tokens:e}){return`<p>${this.parser.parseInline(e)}</p>
`}table(e){let t="",n="";for(let i=0;i<e.header.length;i++)n+=this.tablecell(e.header[i]);t+=this.tablerow({text:n});let r="";for(let i=0;i<e.rows.length;i++){let s=e.rows[i];n="";for(let a=0;a<s.length;a++)n+=this.tablecell(s[a]);r+=this.tablerow({text:n})}return r&&(r=`<tbody>${r}</tbody>`),`<table>
<thead>
`+t+`</thead>
`+r+`</table>
`}tablerow({text:e}){return`<tr>
${e}</tr>
`}tablecell(e){let t=this.parser.parseInline(e.tokens),n=e.header?"th":"td";return(e.align?`<${n} align="${e.align}">`:`<${n}>`)+t+`</${n}>
`}strong({tokens:e}){return`<strong>${this.parser.parseInline(e)}</strong>`}em({tokens:e}){return`<em>${this.parser.parseInline(e)}</em>`}codespan({text:e}){return`<code>${w(e,!0)}</code>`}br(e){return"<br>"}del({tokens:e}){return`<del>${this.parser.parseInline(e)}</del>`}link({href:e,title:t,tokens:n}){let r=this.parser.parseInline(n),i=V(e);if(i===null)return r;e=i;let s=''<a href="''+e+''"'';return t&&(s+='' title="''+w(t)+''"''),s+=">"+r+"</a>",s}image({href:e,title:t,text:n,tokens:r}){r&&(n=this.parser.parseInline(r,this.parser.textRenderer));let i=V(e);if(i===null)return w(n);e=i;let s=`<img src="${e}" alt="${n}"`;return t&&(s+=` title="${w(t)}"`),s+=">",s}text(e){return"tokens"in e&&e.tokens?this.parser.parseInline(e.tokens):"escaped"in e&&e.escaped?e.text:w(e.text)}};var $=class{strong({text:e}){return e}em({text:e}){return e}codespan({text:e}){return e}del({text:e}){return e}html({text:e}){return e}text({text:e}){return e}link({text:e}){return""+e}image({text:e}){return""+e}br(){return""}};var b=class l{options;renderer;textRenderer;constructor(e){this.options=e||T,this.options.renderer=this.options.renderer||new P,this.renderer=this.options.renderer,this.renderer.options=this.options,this.renderer.parser=this,this.textRenderer=new $}static parse(e,t){return new l(t).parse(e)}static parseInline(e,t){return new l(t).parseInline(e)}parse(e,t=!0){let n="";for(let r=0;r<e.length;r++){let i=e[r];if(this.options.extensions?.renderers?.[i.type]){let a=i,o=this.options.extensions.renderers[a.type].call({parser:this},a);if(o!==!1||!["space","hr","heading","code","table","blockquote","list","html","def","paragraph","text"].includes(a.type)){n+=o||"";continue}}let s=i;switch(s.type){case"space":{n+=this.renderer.space(s);continue}case"hr":{n+=this.renderer.hr(s);continue}case"heading":{n+=this.renderer.heading(s);continue}case"code":{n+=this.renderer.code(s);continue}case"table":{n+=this.renderer.table(s);continue}case"blockquote":{n+=this.renderer.blockquote(s);continue}case"list":{n+=this.renderer.list(s);continue}case"html":{n+=this.renderer.html(s);continue}case"def":{n+=this.renderer.def(s);continue}case"paragraph":{n+=this.renderer.paragraph(s);continue}case"text":{let a=s,o=this.renderer.text(a);for(;r+1<e.length&&e[r+1].type==="text";)a=e[++r],o+=`
`+this.renderer.text(a);t?n+=this.renderer.paragraph({type:"paragraph",raw:o,text:o,tokens:[{type:"text",raw:o,text:o,escaped:!0}]}):n+=o;continue}default:{let a=''Token with "''+s.type+''" type was not found.'';if(this.options.silent)return console.error(a),"";throw new Error(a)}}}return n}parseInline(e,t=this.renderer){let n="";for(let r=0;r<e.length;r++){let i=e[r];if(this.options.extensions?.renderers?.[i.type]){let a=this.options.extensions.renderers[i.type].call({parser:this},i);if(a!==!1||!["escape","html","link","image","strong","em","codespan","br","del","text"].includes(i.type)){n+=a||"";continue}}let s=i;switch(s.type){case"escape":{n+=t.text(s);break}case"html":{n+=t.html(s);break}case"link":{n+=t.link(s);break}case"image":{n+=t.image(s);break}case"strong":{n+=t.strong(s);break}case"em":{n+=t.em(s);break}case"codespan":{n+=t.codespan(s);break}case"br":{n+=t.br(s);break}case"del":{n+=t.del(s);break}case"text":{n+=t.text(s);break}default:{let a=''Token with "''+s.type+''" type was not found.'';if(this.options.silent)return console.error(a),"";throw new Error(a)}}}return n}};var S=class{options;block;constructor(e){this.options=e||T}static passThroughHooks=new Set(["preprocess","postprocess","processAllTokens","emStrongMask"]);static passThroughHooksRespectAsync=new Set(["preprocess","postprocess","processAllTokens"]);preprocess(e){return e}postprocess(e){return e}processAllTokens(e){return e}emStrongMask(e){return e}provideLexer(){return this.block?x.lex:x.lexInline}provideParser(){return this.block?b.parse:b.parseInline}};var A=class{defaults=_();options=this.setOptions;parse=this.parseMarkdown(!0);parseInline=this.parseMarkdown(!1);Parser=b;Renderer=P;TextRenderer=$;Lexer=x;Tokenizer=y;Hooks=S;constructor(...e){this.use(...e)}walkTokens(e,t){let n=[];for(let r of e)switch(n=n.concat(t.call(this,r)),r.type){case"table":{let i=r;for(let s of i.header)n=n.concat(this.walkTokens(s.tokens,t));for(let s of i.rows)for(let a of s)n=n.concat(this.walkTokens(a.tokens,t));break}case"list":{let i=r;n=n.concat(this.walkTokens(i.items,t));break}default:{let i=r;this.defaults.extensions?.childTokens?.[i.type]?this.defaults.extensions.childTokens[i.type].forEach(s=>{let a=i[s].flat(1/0);n=n.concat(this.walkTokens(a,t))}):i.tokens&&(n=n.concat(this.walkTokens(i.tokens,t)))}}return n}use(...e){let t=this.defaults.extensions||{renderers:{},childTokens:{}};return e.forEach(n=>{let r={...n};if(r.async=this.defaults.async||r.async||!1,n.extensions&&(n.extensions.forEach(i=>{if(!i.name)throw new Error("extension name required");if("renderer"in i){let s=t.renderers[i.name];s?t.renderers[i.name]=function(...a){let o=i.renderer.apply(this,a);return o===!1&&(o=s.apply(this,a)),o}:t.renderers[i.name]=i.renderer}if("tokenizer"in i){if(!i.level||i.level!=="block"&&i.level!=="inline")throw new Error("extension level must be ''block'' or ''inline''");let s=t[i.level];s?s.unshift(i.tokenizer):t[i.level]=[i.tokenizer],i.start&&(i.level==="block"?t.startBlock?t.startBlock.push(i.start):t.startBlock=[i.start]:i.level==="inline"&&(t.startInline?t.startInline.push(i.start):t.startInline=[i.start]))}"childTokens"in i&&i.childTokens&&(t.childTokens[i.name]=i.childTokens)}),r.extensions=t),n.renderer){let i=this.defaults.renderer||new P(this.defaults);for(let s in n.renderer){if(!(s in i))throw new Error(`renderer ''${s}'' does not exist`);if(["options","parser"].includes(s))continue;let a=s,o=n.renderer[a],p=i[a];i[a]=(...u)=>{let c=o.apply(i,u);return c===!1&&(c=p.apply(i,u)),c||""}}r.renderer=i}if(n.tokenizer){let i=this.defaults.tokenizer||new y(this.defaults);for(let s in n.tokenizer){if(!(s in i))throw new Error(`tokenizer ''${s}'' does not exist`);if(["options","rules","lexer"].includes(s))continue;let a=s,o=n.tokenizer[a],p=i[a];i[a]=(...u)=>{let c=o.apply(i,u);return c===!1&&(c=p.apply(i,u)),c}}r.tokenizer=i}if(n.hooks){let i=this.defaults.hooks||new S;for(let s in n.hooks){if(!(s in i))throw new Error(`hook ''${s}'' does not exist`);if(["options","block"].includes(s))continue;let a=s,o=n.hooks[a],p=i[a];S.passThroughHooks.has(s)?i[a]=u=>{if(this.defaults.async&&S.passThroughHooksRespectAsync.has(s))return(async()=>{let g=await o.call(i,u);return p.call(i,g)})();let c=o.call(i,u);return p.call(i,c)}:i[a]=(...u)=>{if(this.defaults.async)return(async()=>{let g=await o.apply(i,u);return g===!1&&(g=await p.apply(i,u)),g})();let c=o.apply(i,u);return c===!1&&(c=p.apply(i,u)),c}}r.hooks=i}if(n.walkTokens){let i=this.defaults.walkTokens,s=n.walkTokens;r.walkTokens=function(a){let o=[];return o.push(s.call(this,a)),i&&(o=o.concat(i.call(this,a))),o}}this.defaults={...this.defaults,...r}}),this}setOptions(e){return this.defaults={...this.defaults,...e},this}lexer(e,t){return x.lex(e,t??this.defaults)}parser(e,t){return b.parse(e,t??this.defaults)}parseMarkdown(e){return(n,r)=>{let i={...r},s={...this.defaults,...i},a=this.onError(!!s.silent,!!s.async);if(this.defaults.async===!0&&i.async===!1)return a(new Error("marked(): The async option was set to true by an extension. Remove async: false from the parse options object to return a Promise."));if(typeof n>"u"||n===null)return a(new Error("marked(): input parameter is undefined or null"));if(typeof n!="string")return a(new Error("marked(): input parameter is of type "+Object.prototype.toString.call(n)+", string expected"));if(s.hooks&&(s.hooks.options=s,s.hooks.block=e),s.async)return(async()=>{let o=s.hooks?await s.hooks.preprocess(n):n,u=await(s.hooks?await s.hooks.provideLexer():e?x.lex:x.lexInline)(o,s),c=s.hooks?await s.hooks.processAllTokens(u):u;s.walkTokens&&await Promise.all(this.walkTokens(c,s.walkTokens));let h=await(s.hooks?await s.hooks.provideParser():e?b.parse:b.parseInline)(c,s);return s.hooks?await s.hooks.postprocess(h):h})().catch(a);try{s.hooks&&(n=s.hooks.preprocess(n));let p=(s.hooks?s.hooks.provideLexer():e?x.lex:x.lexInline)(n,s);s.hooks&&(p=s.hooks.processAllTokens(p)),s.walkTokens&&this.walkTokens(p,s.walkTokens);let c=(s.hooks?s.hooks.provideParser():e?b.parse:b.parseInline)(p,s);return s.hooks&&(c=s.hooks.postprocess(c)),c}catch(o){return a(o)}}}onError(e,t){return n=>{if(n.message+=`
Please report this to https://github.com/markedjs/marked.`,e){let r="<p>An error occurred:</p><pre>"+w(n.message+"",!0)+"</pre>";return t?Promise.resolve(r):r}if(t)return Promise.reject(n);throw n}}};var L=new A;function k(l,e){return L.parse(l,e)}k.options=k.setOptions=function(l){return L.setOptions(l),k.defaults=L.defaults,N(k.defaults),k};k.getDefaults=_;k.defaults=T;k.use=function(...l){return L.use(...l),k.defaults=L.defaults,N(k.defaults),k};k.walkTokens=function(l,e){return L.walkTokens(l,e)};k.parseInline=L.parseInline;k.Parser=b;k.parser=b.parse;k.Renderer=P;k.TextRenderer=$;k.Lexer=x;k.lexer=x.lex;k.Tokenizer=y;k.Hooks=S;k.parse=k;var at=k.options,lt=k.setOptions,ut=k.use,pt=k.walkTokens,ct=k.parseInline,ht=k,dt=b.parse,kt=x.lex;

if(__exports != exports)module.exports = exports;return module.exports}));

return module.exports;
})();
const proseTags=new Map([["paragraph","p"],["strong","strong"],["em","em"],["del","del"],
  ["blockquote","blockquote"],["br","br"],["hr","hr"]]);
function proseText(text){
  // Decode individual Markdown character references, never whole tags or fragments.
  return text.replace(/&(?:#[0-9]{1,7}|#[xX][0-9a-fA-F]{1,6}|[a-zA-Z][a-zA-Z0-9]{1,31});/g,
    entity=>new DOMParser().parseFromString(entity,"text/html").body.textContent);
}
function appendMarkdown(parent,tokens,files){
  const add=(p,name)=>p.appendChild(document.createElement(name));
  for(const t of tokens){
    const tag=proseTags.get(t.type);
    if(tag){
      const node=add(parent,tag);
      if(t.tokens)appendMarkdown(node,t.tokens,files);
      continue;
    }
    switch(t.type){
      case "space":break;
      case "heading":appendMarkdown(add(parent,"h"+t.depth),t.tokens,files);break;
      case "text":
        if(t.tokens)appendMarkdown(parent,t.tokens,files);
        else parent.append(proseText(t.text));
        break;
      case "escape":parent.append(t.text);break;
      case "codespan":add(parent,"code").textContent=t.text;break;
      case "code":{
        const code=add(add(parent,"pre"),"code");
        code.textContent=t.text;
        if(t.lang)code.dataset.language=t.lang.split(/\s+/)[0];
        break;
      }
      case "link":
      case "image":{
        const file=files?.find(f=>t.href==="rewire://asset/"+f.id&&/^[a-f0-9-]{36}$/.test(f.id));
        if(file){
          parent.append(media.replyResource(file,t.type==="image",t.text));
          break;
        }
        // All other images remain text or explicit web links.
        let url;
        try{url=new URL(proseText(t.href));}catch{}
        let link=parent;
        if(url && /^https?:\/\//i.test(t.href) && !/[\s\\\x00-\x1f]/.test(t.href)){
          link=add(parent,"a");
          link.href=url.href;
          link.target="_blank";
          link.rel="noopener noreferrer";
          link.title=url.href;
        }
        if(t.type==="image")link.append(t.text||"图片");
        else appendMarkdown(link,t.tokens);
        break;
      }
      case "list":{
        const list=add(parent,t.ordered?"ol":"ul");
        if(t.ordered)list.start=t.start;
        for(const item of t.items){
          const li=add(list,"li");
          if(item.task){
            li.className="task";
            const box=add(li,"input");
            box.type="checkbox";
            box.disabled=true;
            box.checked=item.checked;
            box.setAttribute("aria-label",box.checked?"已完成":"未完成");
          }
          appendMarkdown(li,item.tokens,files);
        }
        break;
      }
      case "table":{
        const frame=add(parent,"div");
        frame.className="table-wrap";
        const table=add(frame,"table");
        function row(group,cells,tag){
          const tr=add(group,"tr");
          cells.forEach((cell,i)=>{
            const td=add(tr,tag);
            if(tag==="th")td.scope="col";
            if(t.align[i])td.className=t.align[i];
            appendMarkdown(td,cell.tokens,files);
          });
        }
        row(add(table,"thead"),t.header,"th");
        const body=add(table,"tbody");
        for(const cells of t.rows)row(body,cells,"td");
        break;
      }
      default:parent.append(t.raw); // Raw HTML and unsupported syntax are visible as text.
    }
  }
}
function replyBody(source,files){
  const body=document.createElement("div");
  body.className="reply-md";
  try{
    appendMarkdown(body,marked.lexer(source,{gfm:true,breaks:true}),files);
  }catch{
    body.textContent=source;
    body.className=""; // Preserve the complete literal answer on a parser failure.
  }
  return body;
}
// Mixed desktop messages retain the composer sequence. Never use the
// legacy question fallback, transcript or correction when parts are present.
function duration(seconds,roundUp=true){
  const t=roundUp?Math.ceil(seconds):Math.floor(seconds);
  const pad=n=>String(n).padStart(2,"0");
  return (t>=3600?pad(Math.floor(t/3600))+":":"")+pad(Math.floor(t/60)%60)+":"+pad(t%60);
}
const fileIconsByName=new Map(),fileIconsByExtension=new Map();
for(const icon of document.querySelectorAll(''symbol[id^="file-icon-"]'')){
  const {filenames,extensions}=icon.dataset;
  if(filenames)for(const name of filenames.split(" "))fileIconsByName.set(name,icon.id);
  if(extensions)for(const ext of extensions.split(" "))fileIconsByExtension.set(ext,icon.id);
}
function fileTypeIcon(name,cls="sent-icon"){
  // Match package.json before .json and the longest suffix (.d.ts) before .ts.
  const lower=name.toLowerCase();
  let id=fileIconsByName.get(lower);
  for(let dot=lower.indexOf(".");!id&&dot!==-1;dot=lower.indexOf(".",dot+1)){
    id=fileIconsByExtension.get(lower.slice(dot+1));
  }
  return svgIcon(id||"rw-file",cls);
}
function sentParts(parent,parts,bind,editable=false){
  for(const p of parts){
    if(p.kind==="text"){parent.append(p.text);continue}
    const chip=document.createElement("span");
    chip.className="sent-part";
    chip.dataset.kind=p.kind;
    let icon,caption;
    if(p.kind==="voice"){
      const t=Math.ceil(p.millis/1000);
      const clock=Number.isFinite(t)&&t>0?duration(t):"";
      caption=clock?"语音 "+clock:"语音";
      icon=actionIcon("mic","sent-icon");
    }else if(p.kind==="file"){
      const name=String(p.name||"附件"),chars=Array.from(name);
      icon=fileTypeIcon(name);
      caption=chars.length>27?chars.slice(0,17).join("")+"…"+chars.slice(-8).join(""):name;
      chip.title=name;
    }else continue;
    const title=document.createElement("bdi");
    title.textContent=caption;
    chip.append(icon,title);
    bind?.(chip,p,editable);
    parent.append(chip);
  }
}
function bubble(author,body,kind,ts,parts,bind,files){
  const block=document.createElement("div"),by=document.createElement("div");
  block.className="bubble "+kind;by.className="byline";
  by.textContent=author;
  const content=kind?document.createElement("p"):replyBody(body,files);
  if(kind==="mine"&&Array.isArray(parts)&&parts.length)sentParts(content,parts,bind);
  else if(kind)content.textContent=body;
  if(kind==="failed")content.prepend(actionIcon("warn","warning-icon"));
  block.append(by,content);
  // A legacy reply may have no clock. Never substitute the question or refresh time.
  if(Number.isSafeInteger(ts)&&ts>0&&ts<=253402300799){
    const time=document.createElement("time"),date=new Date(ts*1000);
    const pad=n=>String(n).padStart(2,"0");
    time.dateTime=date.toISOString();
    time.textContent=date.getFullYear()+"-"+pad(date.getMonth()+1)+"-"+pad(date.getDate())+" "+pad(date.getHours())+":"+pad(date.getMinutes());
    block.append(time);
  }
  return block;
}
// A foreground Web/phone reader acknowledges only the answers actually on screen.
// Rendering, an open picker, an obscured tab or revisiting a question alone do not count.
const readAccount=document.body.dataset.webUser;
const readHere=new Set(),onScreen=new Set(),waitingRead=new Set();
let readTimer,postingRead=false;
function scheduleReads(){
  clearTimeout(readTimer);
  if(readAccount&&document.visibilityState==="visible"&&document.hasFocus())
    readTimer=setTimeout(collectReads,450);
}
function collectReads(){
  if(document.visibilityState!=="visible"||!document.hasFocus()||overview?.opened())return;
  const box=list.getBoundingClientRect();
  for(const answer of onScreen){
    const call=answer.dataset.result;
    if(!call||readHere.has(call))continue;
    const rect=answer.getBoundingClientRect(),top=Math.max(rect.top,box.top,0);
    const height=Math.min(rect.bottom,box.bottom,innerHeight)-top;
    if(height<=0||height<Math.min(rect.height,box.height,innerHeight)/2)continue;
    const hit=document.elementFromPoint(rect.left+rect.width/2,top+height/2);
    if(hit&&answer.contains(hit))waitingRead.add(call);
  }
  postReads();
}
async function postReads(){
  if(postingRead||!waitingRead.size)return;
  postingRead=true;
  const seen=Array.from(waitingRead).slice(0,20);
  try{
    const response=await fetch("/",{method:"POST",credentials:"same-origin",
      headers:{"Content-Type":"application/json","X-Rewire":"web-account"},
      body:JSON.stringify({op:"overview",account:readAccount,seen,ackOnly:true})});
    if(response.status===204){
      for(const call of seen){readHere.add(call);waitingRead.delete(call)}
      if(overview)drawPicker();
    }else if(response.status<500){waitingRead.clear()}
  }catch{}finally{
    postingRead=false;
    if(waitingRead.size)setTimeout(postReads,waitingRead.has(seen[0])?5000:100);
  }
}
const readObserver=readAccount&&typeof IntersectionObserver!=="undefined"?
  new IntersectionObserver(entries=>{
    for(const e of entries){
      if(e.isIntersecting&&e.target.isConnected)onScreen.add(e.target);
      else onScreen.delete(e.target);
    }
    scheduleReads();
  },{root:list}):null;
if(readObserver){
  window.addEventListener("focus",scheduleReads);
  document.addEventListener("visibilitychange",scheduleReads);
  list.addEventListener("scroll",scheduleReads,{passive:true});
  window.addEventListener("resize",scheduleReads);
  document.addEventListener("click",scheduleReads);
  document.addEventListener("keyup",scheduleReads);
}
function render(turns,force){
  readObserver?.disconnect();onScreen.clear();
  const wasNearEnd=force||list.scrollHeight-list.scrollTop-list.clientHeight<95;
  const oldTop=list.scrollTop;
  const rows=document.createDocumentFragment();
  media.resetPreviews?.();
  const boundary=turns.reduce((n,t,i)=>t.contextAfter?i:n,-1);
  for(const [index,t] of turns.entries()){
    const mine=bubble("你",t.question,"mine",t.at,t.parts,media.bind);
    media.retry(mine,t,!isArchived()&&index>boundary);
    rows.append(mine);
    if(t.state==="cancelled"){
      const time=mine.querySelector("time")||mine.appendChild(label("span","","cancel-info"));
      time.append(label("span","已取消","cancelled"));
    }else if(["completed","failed"].includes(t.state)){
      const reply=bubble("Rewire",t.answer||"没有收到文字回复。",t.state==="completed"?"":"failed",t.answeredAt,null,null,t.replyFiles);
      rows.append(reply);
      if(readObserver&&t.id&&!readHere.has(t.id)){
        reply.dataset.result=t.id;
        readObserver.observe(reply);
      }
    }
    if(t.contextAfter===true)rows.append(label("div","新上下文从这里开始","context-after"));
  }
  list.replaceChildren(rows);
  el("welcome").hidden=!!turns.length;
  list.scrollTop=wasNearEnd?list.scrollHeight:oldTop;
}
function size(){
  if(!input.getClientRects().length)return;
  const atEnd=list.scrollHeight-list.scrollTop-list.clientHeight<32;
  input.style.height="auto";
  input.style.height=input.scrollHeight+"px"; // The shared composer maximum is enforced by CSS.
  if(atEnd)list.scrollTop=list.scrollHeight;
}

function label(tag,text,cls){
  const part=document.createElement(tag);
  part.textContent=text;
  if(cls)part.className=cls;
  return part;
}
// Match the desktop picker. Labels can repeat. Only the session id selects a target.
function hostId(group){return group?.sessions.find(item=>item.main)?.id}
function agentTag(group){
  if(group.local&&!phone)return "本机";
  const others=groups.filter(g=>g!==group&&g.agent===group.agent);
  if(!others.length)return "";
  const id=hostId(group);
  let n=4;
  while(n<id.length&&others.some(g=>(phone||!g.local)&&hostId(g).endsWith(id.slice(-n))))n++;
  return id.slice(-n);
}
function agentTitle(group){
  const tag=agentTag(group);
  return tag?group.agent+" · "+tag:group.agent;
}
function headerAgent(group){
  const unique=!groups.some(g=>g!==group&&g.agent===group.agent);
  return !handset&&unique?group.agent:agentTitle(group);
}
// Shared desktop and touch directory. Session IDs select the same entries.
// Only the disclosure state belongs to the browser, never names or membership.
function createSessionGroups(){
  const menu=el("group-menu"),sheet=el("group-dialog"),form=el("group-form");
  const field=el("group-name"),destinations=el("group-destinations"),save=el("group-save");
  const cancel=el("group-cancel"),message=el("group-message");
  const titles={"create-group":"新建分组","rename-group":"重命名分组","move-group":"移动分组",
    "dissolve-group":"解散分组","group-session":phone?"移动到分组或项目":"移动到分组","order-row":"调整顺序"};
  if(phone)el("group-session").querySelector("span").textContent=titles["group-session"];
  const folded=new Set(),storage="rewire.collapsedGroups.v1";
  try{
    const saved=JSON.parse(localStorage.getItem(storage));
    if(Array.isArray(saved))for(const key of saved)if(typeof key==="string")folded.add(key);
  }catch{}
  let popup=null,edit=null,drag=null;
  function ordered(group,parent,items){
    const order=group.outline.orders?.[parent];
    if(!order)return items;
    const rank=new Map(order.map((key,i)=>[key,i]));
    return items.sort((a,b)=>(rank.get(a.id)??order.length)-(rank.get(b.id)??order.length));
  }
  function storeFolds(){
    try{localStorage.setItem(storage,JSON.stringify([...folded]))}catch{}
  }
  function hierarchy(group){
    const root={id:"",name:agentTitle(group),children:[],entries:[]};
    const nodes=new Map([["",root]]);
    for(const row of group.outline.folders)nodes.set(row.id,{...row,children:[],entries:[]});
    for(const node of nodes.values())if(node.id)nodes.get(node.parent).children.push(node);
    return {root,nodes};
  }
  function lineage(group,folder){
    const nodes=new Map(group.outline.folders.map(f=>[f.id,f])),chain=[];
    for(let node=nodes.get(folder);node;node=nodes.get(node.parent))chain.unshift(node);
    return chain;
  }
  function path(group,folder){
    return [agentTitle(group),...lineage(group,folder).map(f=>f.name)].join(" / ");
  }
  function unfold(group,folder){
    if(!folder)return;
    for(const node of lineage(group,folder))folded.delete(node.id);
    storeFolds();signature="";
  }
  function reveal(group,key){unfold(group,group?.outline?.members[key])}
  function canDrag(entry,group){
    return !!(canWrite&&entry&&!isArchived(entry)&&!inArchive&&group?.outline?.binding);
  }
  function canMove(entry,group=find(entry?.id)?.group){
    return canDrag(entry,group)&&group.outline.folders.length>0;
  }
  function canSort(entry,group=find(entry?.id)?.group){
    return phone&&canDrag(entry,group)&&hasSibling(group,entry.id,group.outline.members[entry.id]||"");
  }
  function hasSibling(group,key,parent){
    const {members,folders}=group.outline;
    return group.sessions.some(s=>s.id!==key&&(members[s.id]||"")===parent)||
      folders.some(f=>!f.project&&f.id!==key&&f.parent===parent);
  }
  function draggable(button){
    if(phone)return; // Touch scrolling should never start a drag.
    button.draggable=true;
    button.setAttribute("aria-keyshortcuts","Alt+ArrowUp Alt+ArrowDown");
    button.setAttribute("aria-description","拖动排序，或按住 Alt 用上下方向键移动");
  }

  function directoryTree(group){
    const tree=hierarchy(group);
    for(const entry of group.sessions)(tree.nodes.get(group.outline.members[entry.id])||tree.root).entries.push(entry);
    return tree;
  }
  function childrenOf(group,node){
    const rows=!node.id&&node.entries[0]?.main?
      [node.entries[0],...node.children,...node.entries.slice(1)]:[...node.children,...node.entries];
    const children=ordered(group,node.id,rows);
    if(!node.id)children.sort((a,b)=>Number(!!a.project)-Number(!!b.project));
    return children;
  }
  function moreButton(group,folder){
    const button=label("button","",folder?"group-more":"host-more");
    button.type="button";
    if(folder)button.dataset.manage=folder.id;
    else button.dataset.owner=hostId(group);
    button.dataset.tip="更多操作";
    button.setAttribute("aria-label",(folder?.name||agentTitle(group))+" 的更多操作");
    button.setAttribute("aria-controls","group-menu");
    button.setAttribute("aria-haspopup",handset?"dialog":"menu");
    button.setAttribute("aria-expanded","false");
    return button;
  }
  function draw(group,block,sessionRow){
    const {root}=directoryTree(group),owner=hostId(group);
    function contents(node,container,depth){
      for(const child of childrenOf(group,node)){
        if(!child.children){sessionRow(child,container,depth);continue}
        const project=child.project&&group.projects?.find(p=>p.id===child.id);
        const branch=label("div","","session-group"),head=label("div","","group-head");
        const expanded=!folded.has(child.id),toggle=label("button","","group-toggle");
        const body=label("div","","group-children");
        head.style.setProperty("--level",depth);
        head.dataset.machine=owner;
        toggle.type="button";toggle.dataset.folder=child.id;
        branchTitle(toggle,expanded,project?.icon||"folder",child.name);
        if(child.project)head.classList.add("project-head");
        if(project){
          branch.classList.add("project-tree");
          toggle.dataset.project=project.id;
        }
        toggle.setAttribute("aria-controls","branch-"+child.id);
        head.append(toggle);
        if(canWrite&&group.outline.binding){
          if(!child.project)draggable(toggle);
          head.append(moreButton(group,child));
        }
        branch.append(head,body);container.append(branch);
        body.id="branch-"+child.id;body.hidden=!expanded;
        body.setAttribute("role","group");body.setAttribute("aria-label",child.name);
        contents(child,body,depth+1);
        toggle.dataset.tip=child.name+(project?" · "+project.path:"");
        toggle.setAttribute("aria-label",toggle.dataset.tip);
        if(!expanded&&body.querySelector("[aria-current]"))head.classList.add("has-current");
        if(overview)overview.branch(toggle,owner,child.id);
        else if(!expanded&&body.querySelector(".spinner"))toggle.append(actionIcon("spinner","spinner"));
        if(project)projects.files(group,project,body);
        else if(!body.childElementCount){
          const empty=label("p",canWrite&&!phone?"拖入会话或点 ⋯":"暂无会话","group-empty");
          empty.style.setProperty("--level",depth+1);body.append(empty);
        }
      }
    }
    contents(root,block,0);
  }
  function toggleFolder(button){
    const key=button.dataset.folder;
    if(folded.has(key))folded.delete(key);else folded.add(key);
    storeFolds();signature="";drawPicker();
    picker.querySelector(''[data-folder="''+key+''"]'')?.focus({preventScroll:true});
  }

  function hideMenu(restore=false){
    if(!popup)return;
    const {button}=popup;
    popup=null;menu.hidden=true;
    if(handset&&actionSheet.open)actionSheet.close();
    button.setAttribute("aria-expanded","false");
    if(restore)button.focus({preventScroll:true});
  }
  function showMenu(button,last=false){
    const again=popup?.button===button;
    hideMenu();hideActions();hideAppMenu();
    if(again||posting)return;
    const owner=button.dataset.owner||button.parentElement.dataset.machine;
    const group=find(owner)?.group,folder=button.dataset.manage||"";
    if(!group)return;
    // A host can still show status without a writable outline, including legacy directories.
    const binding=group.outline?.binding,manage=canWrite&&!!binding;
    const row=folder&&group.outline?.folders.find(f=>f.id===folder);
    if(folder&&(!manage||!row))return;
    const nested=!!row&&!row.project;
    popup={button,owner,folder,binding,writable:canWrite};
    button.setAttribute("aria-expanded","true");
    menu.setAttribute("aria-label",button.getAttribute("aria-label"));
    for(const item of menu.querySelectorAll("[data-command]")){
      const op=item.dataset.command;
      if(op==="host-status")item.hidden=!!folder;
      else if(op==="session"){
        item.hidden=!canWrite;
        item.disabled=!group.ready||!group.createBinding;
      }
      else if(op==="project")item.hidden=!manage||!!folder;
      else if(op==="project-icon")item.hidden=!folder||nested;
      else if(op==="order-row")item.hidden=!phone||!nested||!hasSibling(group,folder,row.parent);
      else if(op==="create-group"){
        item.hidden=!manage;
        item.querySelector("span").textContent=nested?"新建子分组":"新建分组";
      }
      else item.hidden=!nested;
    }
    menu.hidden=false;
    if(handset){
      el("session-actions-title").textContent=row?.name||agentTitle(group);
      actionSheet.showModal();
    }else placeMenu(menu,button,last);
  }
  // Polling can replace the row while the pointer is moving into its menu.
  function restoreMenu(){
    if(!popup)return;
    const {owner,folder,binding}=popup,group=find(owner)?.group;
    if(!group||canWrite!==popup.writable||group.outline?.binding!==binding)return hideMenu();
    const button=[...picker.querySelectorAll(''[aria-controls="group-menu"]'')].find(b=>
      folder?b.dataset.manage===folder&&b.parentElement.dataset.machine===owner:b.dataset.owner===owner);
    if(!button?.offsetWidth)return hideMenu();
    popup.button=button;
    button.setAttribute("aria-expanded","true");
    menu.querySelector(''[data-command="session"]'').disabled=!group.ready||!group.createBinding;
    if(!handset)placeMenu(menu,button,false,false);
  }
  menu.addEventListener("keydown",e=>menuKeys(e,hideMenu));
  menu.addEventListener("click",e=>{
    const op=e.target.closest("[data-command]")?.dataset.command;
    if(!op||!popup||posting)return;
    const {owner,folder}=popup;
    hideMenu(true);
    if(op==="host-status")hostPage.show(owner);
    else if(op==="session"){hostPage.close();openCreate(owner,folder)}
    else if(op==="project")projects.open(owner);
    else if(op==="project-icon")projects.open(owner,folder);
    else open(op,owner,folder);
  });
  if(!handset){
    window.addEventListener("resize",()=>hideMenu());
    picker.addEventListener("scroll",()=>hideMenu(),{passive:true});
  }
  picker.addEventListener("click",e=>{
    const button=e.target.closest(''[aria-controls="group-menu"]''),toggle=e.target.closest("[data-folder]");
    if(button)showMenu(button);
    if(toggle)toggleFolder(toggle);
  });
  picker.addEventListener("keydown",e=>{
    const button=e.target.closest(''[aria-controls="group-menu"]''),toggle=e.target.closest("[data-folder]");
    if(button&&["ArrowDown","ArrowUp"].includes(e.key)){
      e.preventDefault();showMenu(button,e.key==="ArrowUp");
    }
    if(toggle&&["ArrowLeft","ArrowRight"].includes(e.key)){
      e.preventDefault();
      if((e.key==="ArrowRight")===folded.has(toggle.dataset.folder))toggleFolder(toggle);
    }
  });
  el("group-session").addEventListener("click",()=>{
    const entry=menuEntry;hideActions(true);
    if(canMove(entry))open("group-session",hostId(find(entry.id).group),"",entry);
  });
  el("sort-session").addEventListener("click",()=>{
    const entry=menuEntry;hideActions(true);
    if(canSort(entry))open("order-row",hostId(find(entry.id).group),"",entry);
  });

  // Use the same named anchors as a desktop drop, even for pinned sessions.
  // The first position means "before the first sibling", all others "after".
  function positions(group,parent,key){
    const rows=childrenOf(group,directoryTree(group).nodes.get(parent)).filter(r=>!r.project);
    const index=rows.findIndex(r=>r.id===key);
    edit.previous=index>0?rows[index-1].id:"";
    const others=rows.filter(r=>r.id!==key);
    edit.first=others[0]?.id;
    destinations.querySelectorAll("label").forEach(node=>node.remove());
    for(const sibling of [null,...others]){
      const row=label("label","","destination"),radio=document.createElement("input");
      radio.type="radio";radio.name="destination";radio.value=sibling?.id||"";
      radio.checked=radio.value===edit.previous;
      row.style.setProperty("--level",0);
      row.append(radio,sibling?sessionIcon(sibling.children?"folder":sibling.icon):actionIcon("chevron-up"),
        label("span",sibling?"排在「"+sibling.name+"」后":"排在最前"),actionIcon("check"));
      destinations.append(row);
    }
  }

  function choices(group,current,exclude){
    const {root}=hierarchy(group);
    destinations.querySelectorAll("label").forEach(node=>node.remove());
    function option(node,depth){
      if(node.id&&node.id===exclude)return; // A group cannot go below itself.
      const row=label("label","","destination"),radio=document.createElement("input");
      radio.type="radio";radio.name="destination";radio.value=node.id;
      radio.checked=node.id===current;
      row.style.setProperty("--level",depth);
      const project=node.project&&group.projects?.find(p=>p.id===node.id);
      row.append(radio,node.id?sessionIcon(project?.icon||"folder"):actionIcon("monitor"),
        label("span",node.id?node.name+(project?" · 项目":""):"主机下（不分组）"),actionIcon("check"));
      destinations.append(row);
      for(const child of ordered(group,node.id,node.children))option(child,depth+1);
    }
    option(root,0);
  }
  function open(op,owner,folder,session=null){
    const group=find(owner)?.group;
    if(posting||!canWrite||!group?.outline?.binding||sheet.open)return;
    const row=group.outline.folders.find(f=>f.id===folder);
    const naming=op==="create-group"||op==="rename-group",dissolving=op==="dissolve-group";
    const current=session?group.outline.members[session.id]||"":row?.parent||"";
    edit={op,owner,folder,session,current,binding:group.outline.binding,naming,dissolving,original:row?.name,error:""};
    el("group-title").textContent=op==="create-group"&&folder&&!row?.project?"新建子分组":titles[op];
    el("group-path").textContent=session?path(group,current)+" / "+session.name:path(group,folder);
    save.textContent=op==="create-group"?"新建":dissolving?"解散":naming?"保存":"移动";
    el("group-field").hidden=!naming;
    field.value=op==="rename-group"?row.name:"";
    destinations.hidden=naming||dissolving;
    if(op==="order-row")positions(group,current,session?.id||folder);
    else if(!destinations.hidden)choices(group,current,folder);
    validate();sheet.showModal();
    if(naming){field.focus();field.select()}
    else if(dissolving)cancel.focus();
    else destinations.querySelector(":checked")?.focus();
  }
  function validate(){
    if(!edit)return false;
    const {owner,op,folder,session,binding,current,naming,dissolving}=edit;
    const group=find(owner)?.group,folders=group?.outline?.folders;
    const stale=!canWrite||group?.outline?.binding!==binding||
      session&&!group.sessions.some(s=>s.id===session.id);
    let problem=stale?"会话或分组已变化，请关闭后重新选择。":edit.error;
    const name=field.value.trim(),parent=op==="create-group"?folder:current;
    if(!problem&&naming){
      if([...name].length>64||/[\x00-\x1f\x7f-\x9f\u2028-\u202e\u2066-\u2069]/u.test(name))problem="请使用不超过 64 个字符的单行名称。";
      else if(folders.some(f=>!f.project&&f.parent===parent&&f.name===name&&(op!=="rename-group"||f.id!==folder)))problem="这里已经有同名分组。";
    }
    const selected=destinations.querySelector(":checked")?.value;
    if(!problem&&op==="move-group"){
      const name=folders.find(f=>f.id===folder).name;
      if(folders.some(f=>!f.project&&f.id!==folder&&f.parent===selected&&f.name===name))problem="目标位置已有同名分组。";
    }
    const busy=!!posting;
    message.textContent=busy?"正在保存…":problem||(dissolving?"其中的会话和子分组将移到上一级，聊天记录会保留。":"");
    message.hidden=!message.textContent;
    save.disabled=busy||!!problem||(naming?!name||op==="rename-group"&&name===edit.original:
      op==="order-row"?!edit.first||selected===edit.previous:!dissolving&&selected===current);
    field.disabled=destinations.disabled=cancel.disabled=busy;
    return !save.disabled;
  }
  function cancelEdit(){if(!posting)sheet.close()}
  onBackdrop(sheet,cancelEdit);
  sheet.addEventListener("cancel",e=>{if(posting)e.preventDefault()});
  sheet.addEventListener("close",()=>{if(!sheet.open)edit=null});
  cancel.addEventListener("click",cancelEdit);
  form.addEventListener("input",()=>{if(edit)edit.error="";validate()});
  form.addEventListener("submit",e=>{
    e.preventDefault();
    if(!sheet.open||!validate())return;
    const {op,folder,owner,binding,session}=edit,name=field.value.trim();
    const destination=destinations.querySelector(":checked")?.value;
    if(op==="order-row"){
      move({owner,binding,item:session?.id||folder},edit.current,destination||edit.first,destination?"after":"before");
      return;
    }
    const detail=op==="create-group"?{parent:folder,name}:op==="rename-group"?{folder,name}:
      op==="group-session"?{session:session.id,folder:destination}:
      op==="move-group"?{folder,parent:destination}:{folder};
    sync({op,binding,...detail},owner);
  });

  function failed(text){
    if(edit&&sheet.open)edit.error=text;
    else notice(text);
  }
  function finish(packet,owner,ok,data){
    if(!ok){
      failed(({"group-exists":"上一级或目标位置已有同名分组，请先重命名。","group-cycle":"不能移动到自己的子分组。",
        "stale-group":"分组已变化，请重新选择。",archived:"会话已归档。",restricted:"此设备仅可查看会话。"
      })[data.reason]||"分组未更新，请核对会话列表。");
      return;
    }
    const group=find(owner)?.group,{outline,folder}=data;
    if(!data.ok||data.owner!==owner||!outline?.binding||!Array.isArray(outline.folders)||
        !outline.members||group?.outline?.binding!==packet.binding)throw Error();
    if(packet.op==="order-row"){
      const keys=outline.orders?.[packet.parent],at=keys?.indexOf(packet.item);
      if(data.item!==packet.item||!Number.isInteger(at)||at<0||
          (packet.edge==="inside"?at!==keys.length-1:keys[at+(packet.edge==="before"?1:-1)]!==packet.anchor))throw Error();
      group.outline=outline;
      if(sheet.open){sheet.close();edit=null}
      unfold(group,packet.parent);
      drawPicker();
      const moved=picker.querySelector(''[data-session="''+packet.item+''"],[data-folder="''+packet.item+''"]'');
      moved?.scrollIntoView({block:"nearest"});
      return;
    }
    if(packet.session&&(outline.members[packet.session]||"")!==packet.folder)throw Error();
    if(sheet.open)sheet.close();
    edit=null;
    const removed=packet.op==="dissolve-group";
    if(removed){folded.delete(folder);storeFolds()}
    group.outline=outline;
    if(foldedHosts.has(owner)){setHostFold(owner,false);signature=""}
    if(!removed)unfold(group,folder);
    drawPicker();
    const target=packet.session?picker.querySelector(''[data-session="''+packet.session+''"]''):
      picker.querySelector(''[data-folder="''+folder+''"]'');
    target?.scrollIntoView({block:"nearest"});
    const destination=outline.folders.find(f=>f.id===folder);
    if(packet.session)notice(destination?"已移到「"+destination.name+"」":"已移回主机下");
    if(removed)notice("已解散分组，内容已移到上一级");
  }

  // A relative drop names both rows. Never send DOM indices, which differ
  // across filtered, collapsed and concurrently refreshed directories.
  function sourceFor(button){
    if(!button?.draggable||posting||inArchive||!canWrite)return;
    const owner=button.closest(".agent-block").dataset.machine,group=find(owner)?.group;
    const item=button.dataset.session||button.dataset.folder;
    if(!group?.outline?.binding||!item)return;
    return {owner,item,binding:group.outline.binding,button};
  }
  function parentOf(row){return row.closest(".group-children")?.id.slice("branch-".length)||""}
  function rowId(row){
    if(!row||row.matches(".project-tree"))return "";
    if(row.matches(".session-group"))return row.querySelector(".group-toggle").dataset.folder;
    return (row.matches(".session-item")?row:row.querySelector(".session-item"))?.dataset.session||"";
  }
  function rowOf(button){
    return button.closest(".session-row")||(button.dataset.folder?button.closest(".session-group"):button);
  }
  function move(source,parent,anchor,edge){
    sync({op:"order-row",binding:source.binding,item:source.item,parent,anchor,edge},source.owner);
  }
  picker.addEventListener("keydown",e=>{
    if(!e.altKey||e.ctrlKey||e.metaKey||e.shiftKey||!["ArrowUp","ArrowDown"].includes(e.key))return;
    const source=sourceFor(e.target);
    if(!source)return;
    e.preventDefault();
    const row=rowOf(source.button),up=e.key==="ArrowUp";
    const anchor=rowId(up?row.previousElementSibling:row.nextElementSibling);
    if(anchor)move(source,parentOf(row),anchor,up?"before":"after");
  });

  let marker=null,scrollFrame=0,scrollSpeed=0;
  function clearDrop(){
    if(marker){
      marker.removeAttribute("data-drop");
      marker.style.removeProperty("--drop-start");
    }
    marker=null;
  }
  function endDrag(){
    if(!drag)return;
    drag.button.classList.remove("drag-source");
    drag=null;clearDrop();
    cancelAnimationFrame(scrollFrame);scrollSpeed=scrollFrame=0;
    picker.classList.remove("sorting");
    // Process any list changes deferred while the user held the mouse down.
    queueMicrotask(drawPicker);
  }
  function scrollRail(){
    scrollFrame=0;
    if(!drag||!scrollSpeed)return;
    const before=picker.scrollTop;
    picker.scrollTop+=scrollSpeed;
    if(before!==picker.scrollTop)scrollFrame=requestAnimationFrame(scrollRail);
  }
  function autoScroll(y){
    const box=picker.getBoundingClientRect(),distance=Math.min(y-box.top,box.bottom-y);
    scrollSpeed=distance<32?(y<box.top+32?-1:1)*Math.ceil((32-distance)/5):0;
    if(scrollSpeed&&!scrollFrame)scrollFrame=requestAnimationFrame(scrollRail);
  }
  picker.addEventListener("dragstart",e=>{
    drag=sourceFor(e.target.closest("button[draggable=true]"));
    if(!drag)return;
    hideMenu();hideActions();
    if(!undoEntry)archiveNotice.hidden=true;
    e.dataTransfer.effectAllowed="move";
    e.dataTransfer.setData("application/x-rewire-session",drag.item);
    const source=drag;
    requestAnimationFrame(()=>{
      if(drag!==source)return;
      picker.classList.add("sorting");
      source.button.classList.add("drag-source");
    });
  });
  function dropTarget(e){
    if(!drag||posting||!canWrite||inArchive)return;
    if(find(drag.owner)?.group.outline?.binding!==drag.binding)return;
    const block=e.target.closest(".agent-block");
    if(block?.dataset.machine!==drag.owner)return;
    const row=e.target.closest(".session-row,.group-head,.group-empty,.node-label,.session-item");
    if(!row)return;
    const source=rowOf(drag.button);
    if(source.contains(row))return;
    if(row.matches(".project-head")){
      return {target:row,parent:row.querySelector(".group-toggle").dataset.folder,anchor:"",edge:"inside"};
    }
    if(row.matches(".node-label,.group-empty")){
      return {target:row,parent:parentOf(row),anchor:"",edge:"inside"};
    }
    const box=row.getBoundingClientRect(),ratio=(e.clientY-box.top)/box.height;
    const head=row.matches(".group-head");
    const target=head?row.parentElement:row.closest(".session-row")||row;
    const anchor=rowId(target);
    if(!anchor||anchor===drag.item)return;
    if(head&&ratio>=.23&&ratio<=.77)return {target:row,parent:anchor,anchor:"",edge:"inside"};
    const edge=ratio<.5?"before":"after";
    if((edge==="before"?target.previousElementSibling:target.nextElementSibling)===source)return;
    return {target,parent:parentOf(target),anchor,edge};
  }
  picker.addEventListener("dragover",e=>{
    if(!drag)return;
    autoScroll(e.clientY);
    const to=dropTarget(e);
    if(!to){clearDrop();return}
    e.preventDefault();e.dataTransfer.dropEffect="move";
    if(marker!==to.target){
      clearDrop();marker=to.target;
      if(to.edge!=="inside"){
        const button=marker.matches(".session-item")?marker:marker.querySelector(".group-toggle,.session-item");
        marker.style.setProperty("--drop-start",getComputedStyle(button).paddingLeft);
      }
    }
    marker.dataset.drop=to.edge;
  });
  picker.addEventListener("dragleave",e=>{
    if(!picker.contains(e.relatedTarget)){scrollSpeed=0;clearDrop()}
  });
  picker.addEventListener("drop",e=>{
    if(!drag)return;
    e.preventDefault();
    const to=dropTarget(e),source=drag;
    endDrag();
    if(to)move(source,to.parent,to.anchor,to.edge);
    else if(find(source.owner)?.group.outline?.binding!==source.binding)notice("列表已变化，请重新拖动");
  });
  document.addEventListener("dragend",endDrag);
  window.addEventListener("blur",endDrag);
  return {draw,moreButton,canMove,canSort,canDrag,draggable,dragging:()=>!!drag,hideMenu,restoreMenu,path,reveal,validate,finish,failed,
    isEdit:op=>Object.hasOwn(titles,op)};
}
// Desktop only. The directory supplies live activity, the account supplies
// outstanding result ids. Opening the overview never acknowledges a result.
function createSessionOverview(){
  const titles={active:"进行中",unread:"待看",attention:"需关注"};
  const empty={active:"没有正在处理的任务",unread:"没有待看的回复",attention:"没有需要关注的会话"};
  const bar=label("button","","overview-bar"),panel=label("section","","overview-panel");
  const header=label("div","","overview-title"),dismiss=label("button","","icon-button");
  const body=label("div","","overview-list"),hint=label("p","","overview-note");
  const counters={},flags=new Map(),branches=new Map();
  let jump=null,stamp="",rows,unread={},busy=new Set(),offline=false;
  let polling=false,unavailable=false,offset=0;
  panel.id="session-overview";panel.hidden=true;
  panel.setAttribute("role","dialog");panel.setAttribute("aria-label","会话概览");
  bar.type="button";
  bar.setAttribute("aria-haspopup","dialog");
  bar.setAttribute("aria-controls",panel.id);
  bar.setAttribute("aria-expanded","false");
  bar.addEventListener("click",()=>panel.hidden?open():close(true));
  dismiss.type="button";dismiss.setAttribute("aria-label","关闭会话概览");
  dismiss.append(actionIcon("close"));
  dismiss.addEventListener("click",()=>close(true));
  header.append(label("h2","会话概览"),dismiss);
  hint.hidden=true;panel.append(header,hint,body);
  function glyph(kind,animate=false){
    if(kind==="unread")return label("span","","overview-dot");
    if(kind==="attention")return actionIcon("warn","overview-warning");
    return actionIcon("spinner",animate?"spinner":"overview-active");
  }
  for(const [kind,title] of Object.entries(titles)){
    const counter=label("span","","overview-count");
    counter.dataset.overview=kind;
    counter.append(glyph(kind),label("span",title,"overview-label"),label("b","0"));
    counters[kind]=counter;bar.append(counter);
  }
  el("picker").querySelector(".picker-head").after(bar);
  room.append(panel);

  function position(){
    if(panel.hidden)return;
    const box=bar.getBoundingClientRect();
    if(!box.width){close();return}
    const side=box.right+panel.offsetWidth+16<=innerWidth;
    const x=side?box.right+8:Math.max(8,Math.min(box.left,innerWidth-panel.offsetWidth-8));
    const y=Math.min(side?box.top:box.bottom+4,Math.max(8,innerHeight-220));
    panel.style.left=x+"px";panel.style.top=y+"px";
    panel.style.maxHeight=Math.max(0,innerHeight-y-8)+"px";
  }
  function open(){
    panel.hidden=false;
    bar.setAttribute("aria-expanded","true");
    stamp=JSON.stringify([rows,unavailable,offline]);
    renderPanel();
    body.scrollTop=0;
    dismiss.focus({preventScroll:true});
  }
  function close(refocus=false){
    if(panel.hidden)return;
    bar.setAttribute("aria-expanded","false");
    panel.hidden=true;
    if(refocus)bar.focus({preventScroll:true});
    scheduleReads();
  }
  function outside(event){
    if(!panel.hidden&&!bar.contains(event.target)&&!panel.contains(event.target))close();
  }
  document.addEventListener("pointerdown",outside,true);
  document.addEventListener("focusin",outside);
  document.addEventListener("keydown",event=>{
    if(!panel.hidden&&event.key==="Escape"){
      event.preventDefault();event.stopPropagation();close(true);
    }
  },true);
  window.addEventListener("resize",position);
  new ResizeObserver(position).observe(bar);

  function select(row){
    close();
    if(inArchive){inArchive=false;if(direct)direct.section.hidden=false}
    jump=row.result?{key:row.key,result:row.result}:null;
    choose(row.key,true,true);
  }
  function reveal(){
    if(!jump||jump.key!==id||!view)return;
    const answer=Array.from(list.querySelectorAll("[data-result]")).find(e=>e.dataset.result===jump.result);
    if(!answer)return;
    const box=list.getBoundingClientRect(),rect=answer.getBoundingClientRect();
    if(!box.height||!rect.height)return;
    list.scrollTop+=rect.top-box.top-Math.max(0,(box.height-rect.height)/2);
    jump=null;scheduleReads();
  }
  function renderPanel(){
    const top=body.scrollTop,focus=document.activeElement;
    const bucket=focus.closest("[data-bucket]")?.dataset.bucket,key=focus.dataset.openSession;
    const frag=document.createDocumentFragment();
    let restore;
    hint.hidden=!unavailable&&!offline;
    hint.textContent=offline?"连接中断，正在重连。":"暂时无法更新已读状态，正在重试。";
    for(const kind of ["attention","unread","active"]){
      const section=label("section",""),head=label("h3","");
      section.tabIndex=-1;section.dataset.bucket=kind;
      section.setAttribute("aria-label",titles[kind]);
      head.append(glyph(kind),label("span",titles[kind]),label("span",String(rows[kind].length)));
      section.append(head);frag.append(section);
      if(bucket===kind)restore=section;
      if(!rows[kind].length)section.append(label("p",empty[kind],"overview-empty"));
      for(const row of rows[kind]){
        const line=label("div","","overview-line"),link=label("button","","overview-entry");
        link.type="button";link.dataset.openSession=row.key;
        link.dataset.tip=row.path+" / "+row.name+" · "+row.status;
        link.append(sessionIcon(row.icon),label("span",row.name,"overview-name"),
          label("span",row.status,"overview-status"),label("span",row.path,"overview-path"));
        link.addEventListener("click",()=>select(row));
        if(bucket===kind&&row.key===key)restore=link;
        line.append(link);section.append(line);
        if(row.checkable){
          const done=label("button","已核对","overview-checked");
          done.type="button";done.dataset.tip="已核对会话记录，移除发送待确认提示";
          done.addEventListener("click",()=>{
            const pending=unconfirmed.get(row.key);
            if(!pending||pending.request!==row.checkable||row.key!==id||posting)return;
            pending.checked=true;clearSendWarning();drawPicker();
          });
          line.append(done);
        }
      }
    }
    body.replaceChildren(frag);position();
    body.scrollTop=top;restore?.focus({preventScroll:true});
  }
  function elapsed(at){
    if(!at)return "新回复";
    const mins=Math.floor((Date.now()/1000-at)/60);
    if(mins<1)return "刚刚";
    if(mins<60)return mins+" 分钟前";
    if(mins<1440)return Math.floor(mins/60)+" 小时前";
    return Math.floor(mins/1440)+" 天前";
  }
  function update(){
    rows={active:[],unread:[],attention:[]};
    flags.clear();branches.clear();
    for(const group of groups){
      const owner=hostId(group),outline=group.outline;
      const folders=new Map(outline?.folders.map(f=>[f.id,f.parent]));
      for(const item of group.sessions){
        const key=item.id,folder=outline?.members[key]||"";
        const lost=offline||!group.ready||item.online===false;
        const pending=unconfirmed.get(key);
        const uncertain=pending&&!pending.checked&&!pending.confirmed&&!(posting===true&&key===id);
        const notes=(unread[key]||[]).filter(n=>!readHere.has(n.id));
        const kinds=[];
        function add(kind,status,matches=[],checkable){
          const at=matches.reduce((latest,n)=>Math.max(latest,n.at),0);
          const path=outline?grouping.path(group,folder):agentTitle(group);
          rows[kind].push({key,name:item.name,icon:item.icon,path,status:status||elapsed(at),
            result:matches[0]?.id,at,checkable});
          kinds.push(kind);
        }
        if(!lost&&busy.has(key)){
          add("active",item.waiting?(item.busy?"处理中 · ":"")+"排队 "+item.waiting:"处理中");
        }
        const fresh=notes.filter(n=>!n.failed),failed=notes.filter(n=>n.failed);
        if(fresh.length)add("unread","",fresh);
        const issue=uncertain?"发送待确认":lost&&busy.has(key)?"断线前处理中":failed.length?"任务未完成":"";
        if(issue){
          const checkable=uncertain&&id===key&&view?.binding&&!posting&&!direct?.active()&&
            !room.matches(".viewing-host,.viewing-file")?pending.request:null;
          add("attention",issue,failed,checkable);
        }
        if(!kinds.length)continue;
        flags.set(key,kinds);
        // Folded branches summarize all descendants, including nested projects.
        for(let parent=folder;parent!=null;parent=parent?folders.get(parent)||"":null){
          const index=owner+":"+parent;
          if(!branches.has(index))branches.set(index,new Set());
          for(const kind of kinds)branches.get(index).add(kind);
        }
      }
    }
    for(const kind of ["unread","attention"])rows[kind].sort((a,b)=>b.at-a.at);
    // Closed panels only need counts. Avoid serializing uploaded icons then.
    const counts=Object.values(rows).map(entries=>entries.length);
    const next=JSON.stringify(panel.hidden?counts:[rows,unavailable,offline]);
    if(stamp!==next){
      stamp=next;
      bar.classList.toggle("wide-count",counts.some(n=>n>=10));
      const summary=["会话概览"];
      for(const [kind,counter] of Object.entries(counters)){
        const n=rows[kind].length;
        counter.lastElementChild.textContent=n>99?"99+":String(n);
        counter.classList.toggle("has-items",n>0);
        summary.push(titles[kind]+" "+n);
      }
      bar.dataset.tip=summary.join("，");
      bar.setAttribute("aria-label",bar.dataset.tip);
      if(!panel.hidden)renderPanel();
    }
    return Array.from(flags);
  }
  function mark(button,kinds){
    if(!kinds)return;
    const marks=label("span","","overview-marks");
    const labels=[];
    for(const kind of Object.keys(titles)){
      if(!kinds.has(kind))continue;
      marks.append(glyph(kind,true));labels.push(titles[kind]);
    }
    marks.dataset.tip=labels.join(" · ");
    marks.setAttribute("aria-hidden","true");
    const description=button.getAttribute("aria-description");
    button.setAttribute("aria-description",[description,marks.dataset.tip].filter(Boolean).join("，"));
    button.append(marks);
  }
  // Keep the previous confirmed activity while a host is offline, even if
  // the disconnected directory reports an empty queue. Drop archived rows.
  function directory(){
    const next=new Set();
    for(const group of groups)for(const item of group.sessions){
      if((!item.paused&&working(item))||((!group.ready||item.online===false)&&busy.has(item.id)))next.add(item.id);
    }
    busy=next;offline=false;
    refresh();
  }
  function clearSendWarning(){
    if(issue===uncertainSend||issue===missingSend){issue="";controls()}
  }
  async function refresh(){
    if(polling||document.hidden)return;
    polling=true;
    const pending=Array.from(unconfirmed).filter(([,p])=>!p.confirmed&&!p.checked);
    const check=pending.slice(offset).concat(pending.slice(0,offset)).slice(0,8).map(([key,p])=>[key,p.request]);
    offset=pending.length?(offset+check.length)%pending.length:0;
    const controller=new AbortController(),timer=setTimeout(()=>controller.abort(),8000);
    try{
      const response=await fetch("/",{method:"POST",credentials:"same-origin",cache:"no-store",
        signal:controller.signal,headers:{"Content-Type":"application/json","X-Rewire":"web-account"},
        body:JSON.stringify({op:"overview",account:readAccount,seen:[],check})});
      if(response.status===401)window.dispatchEvent(new Event("rewire-sign-in"));
      if(!response.ok)throw Error();
      const data=await response.json();
      if(!data.unread||!Array.isArray(data.confirmed))throw Error();
      unread=data.unread;unavailable=false;
      for(const [key,p] of unconfirmed){
        if(!data.confirmed.includes(p.request))continue;
        p.confirmed=true;
        if(key===id&&!posting)clearSendWarning();
      }
    }catch{unavailable=true}
    finally{clearTimeout(timer);polling=false}
    drawPicker();
  }
  // The button can be clicked before the first directory response.
  update();
  return {update,directory,offline:()=>{offline=true},close,opened:()=>!panel.hidden,reveal,cancelJump:()=>{jump=null},
    decorate:(button,key)=>{if(flags.has(key))mark(button,new Set(flags.get(key)))},
    branch:(button,owner,folder)=>mark(button,branches.get(owner+":"+folder))};
}
// Only the desktop owner workspace mounts this control. Uploads do not select
// a session or modify its draft. Closing the dialog leaves the transfer running.
function mountSharedFiles(){
  const launch=label("button","","shared-launch"),panel=label("dialog","");
  launch.type="button";launch.id="shared-open";
  launch.setAttribute("aria-haspopup","dialog");launch.setAttribute("aria-controls","shared-files");
  const badge=label("span","");
  launch.append(sessionIcon("cloud"),label("span","共享文件"),badge);
  el("picker").querySelector(".overview-bar").after(launch);
  panel.id="shared-files";panel.setAttribute("aria-labelledby","shared-title");
  panel.innerHTML=`
    <header>
      <h2 id="shared-title">共享文件</h2>
      <button type="button" id="shared-add" disabled>上传文件</button>
      <input type="file" id="shared-pick" multiple hidden>
      <button type="button" class="icon-button" id="shared-close" aria-label="关闭共享文件"></button>
    </header>
    <p class="shared-guide">各主机的会话都能列出和取用这里的文件。直接说文件名或要求取回全部，同名时可复制引用。</p>
    <div class="shared-tools">
      <label><input type="search" id="shared-search" aria-label="搜索共享文件" placeholder="搜索文件名或编号" autocomplete="off"></label>
      <button type="button" class="icon-button" id="shared-refresh" aria-label="刷新共享文件" data-tip="刷新"></button>
      <span id="shared-count"></span>
    </div>
    <div id="shared-transfer" hidden>
      <span></span><strong></strong><button type="button" id="shared-cancel">取消上传</button>
      <progress max="1" value="0" aria-label="上传进度"></progress>
    </div>
    <p id="shared-feedback" role="status"></p>
    <input id="shared-manual" aria-label="手动复制文件引用" readonly hidden>
    <div id="shared-list" role="list" aria-label="已上传文件"></div>
    <footer><span id="shared-limit"></span><span id="shared-usage"></span></footer>
    <div class="shared-drop" hidden>松开以上传到共享文件</div>`;
  document.body.append(panel);
  const pick=el("shared-pick"),add=el("shared-add"),refresh=el("shared-refresh");
  const search=el("shared-search"),rows=el("shared-list"),feedback=el("shared-feedback");
  const manual=el("shared-manual"),transfer=el("shared-transfer"),cancel=el("shared-cancel");
  const drop=panel.querySelector(".shared-drop"),progress=transfer.querySelector("progress");
  add.prepend(actionIcon("upload"));el("shared-close").append(actionIcon("close"));
  search.before(actionIcon("search"));refresh.append(actionIcon("reset"));
  let state,loading=false,upload=null,deleting=false;
  const date=new Intl.DateTimeFormat("zh-CN",{year:"numeric",month:"2-digit",day:"2-digit",hour:"2-digit",minute:"2-digit",hour12:false});
  function sizeText(bytes){
    const i=bytes?Math.min(3,Math.floor(Math.log(bytes)/Math.log(1024))):0;
    return Number((bytes/1024**i).toFixed(1))+" "+["B","KiB","MiB","GiB"][i];
  }
  function report(text,error=false){
    manual.hidden=true;
    feedback.textContent=text;feedback.classList.toggle("error",error);
  }
  function syncControls(){
    const busy=!!upload||deleting||loading;
    refresh.disabled=busy;add.disabled=busy||!state;
    for(const b of rows.querySelectorAll(".shared-delete"))b.disabled=busy;
    transfer.hidden=!upload;
  }
  async function post(data,headers={},signal){
    const binary=data instanceof Blob;
    const res=await fetch("/",{method:"POST",credentials:"same-origin",cache:"no-store",signal,
      headers:{"X-Rewire":"shared-files-v1","Content-Type":binary?"application/octet-stream":"application/json",...headers},
      body:binary?data:JSON.stringify(data)});
    if(res.status===401)window.dispatchEvent(new Event("rewire-sign-in"));
    if(!res.ok){
      const err=Error(({400:"文件名或请求无效。",401:"请重新登录。",403:"当前账号或设备无权使用共享文件。",
        404:"文件已删除或上传已过期，请刷新。",409:"上传进度不一致，请重新上传。",413:"文件超过单个文件上限。",
        507:"存储空间或文件数量已达上限，请先清理。"})[res.status]||"服务暂时不可用，请重试。");
      err.status=res.status;throw err;
    }
    return res.status===204?null:res.json();
  }
  function reason(err){return err.status?err.message:"连接中断，请检查网络并刷新文件列表。"}
  async function copy(item){
    const ref="rwfile:"+item.id;
    try{
      await navigator.clipboard.writeText(ref);
      report("已复制「"+item.name+"」的引用，粘贴到目标会话即可。");
    }catch{
      report("浏览器未允许自动复制，请复制下方选中的引用。");
      manual.hidden=false;manual.value=ref;manual.focus();manual.select();
    }
  }
  async function remove(item){
    if(deleting||loading||upload||!confirm("删除共享文件「"+item.name+"」（"+item.id.slice(0,8)+"）？\n所有会话将无法再用该引用取件。已下载的副本会保留。"))return;
    deleting=true;syncControls();
    try{
      await post({op:"delete",id:item.id});
      report("已删除「"+item.name+"」。");
      await reload();
    }catch(err){report(reason(err),true)}
    finally{deleting=false;syncControls()}
  }
  function render(){
    if(!state)return;
    const q=search.value.trim().toLowerCase().replace(/^rwfile:/,"");
    const matches=state.files.filter(item=>item.name.toLowerCase().includes(q)||item.id.includes(q));
    el("shared-count").textContent=(q?matches.length+" / ":"")+state.files.length+" 个文件";
    el("shared-usage").textContent="已用 "+sizeText(state.used)+" / "+sizeText(state.capacity);
    el("shared-limit").textContent="单文件上限 "+sizeText(state.maxFile)+" · 手动清理";
    const content=document.createDocumentFragment();
    if(!matches.length){
      const empty=label("div","","shared-empty");
      empty.append(q?actionIcon("search"):sessionIcon("cloud"),
        label("strong",q?"没有匹配的文件":"拖放文件到这里"),
        label("span",q?"试试其他文件名或编号":"也可以点击「上传文件」选择一个或多个文件"));
      content.append(empty);
    }
    for(const item of matches){
      const row=label("div","","shared-item"),info=label("div","","shared-info");
      row.setAttribute("role","listitem");
      const name=label("b",item.name);name.title=item.name;name.dir="auto";
      const meta=label("span",sizeText(item.size)+"  ·  "+date.format(item.created*1000)+"  ·  "+item.id.slice(0,8));
      meta.title=item.id;info.append(name,meta);
      const ref=label("button","复制引用","shared-copy"),download=label("a","","icon-button");
      const del=label("button","删除","shared-delete");
      ref.type=del.type="button";ref.addEventListener("click",()=>copy(item));
      del.addEventListener("click",()=>remove(item));
      download.href="/?shared-file="+encodeURIComponent(item.id);download.download=item.name;
      download.setAttribute("aria-label","下载 "+item.name);download.dataset.tip="下载原件";
      download.append(actionIcon("download"));
      row.append(fileTypeIcon(item.name,"shared-icon"),info,ref,download,del);content.append(row);
    }
    rows.replaceChildren(content);syncControls();
  }
  async function reload(){
    if(loading)return;
    loading=true;syncControls();
    if(!state)report("正在读取文件列表…");
    try{
      state=await post({op:"list"});
      state.files.sort((a,b)=>b.created-a.created||b.id.localeCompare(a.id));
      if(feedback.textContent==="正在读取文件列表…")report("");
      render();
    }catch(err){report(reason(err),true)}
    finally{loading=false;syncControls()}
  }
  async function sendFile(file,signal){
    if(file.size>state.maxFile)throw Object.assign(Error("单文件上限为 "+sizeText(state.maxFile)+"。"),{status:413});
    const {id,chunk}=await post({op:"begin",name:file.name,size:file.size},{},signal);
    try{
      for(let offset=0;offset<file.size;){
        const part=file.slice(offset,offset+chunk);
        const headers={"X-Rewire-File":id,"X-Rewire-Offset":String(offset)};
        let ack;
        try{ack=await post(part,headers,signal)}
        catch(err){
          if(signal.aborted||err.status)throw err;
          ack=await post(part,headers,signal);
        }
        if(ack.offset!==offset+part.size)throw Error();
        offset=ack.offset;progress.value=offset/file.size;
        badge.textContent=transfer.querySelector("strong").textContent=Math.floor(progress.value*100)+"%";
      }
      cancel.disabled=true;
      await post({op:"finish",id},{},signal);
    }catch(err){
      await post({op:"cancel",id}).catch(()=>{});
      throw err;
    }
  }
  async function uploadFiles(files){
    if(!files.length||add.disabled)return;
    upload=new AbortController();syncControls();report("");search.value="";
    let done=0;
    try{
      for(const file of files){
        cancel.disabled=false;progress.value=0;
        transfer.querySelector("span").textContent=(done+1)+" / "+files.length+"  "+file.name;
        badge.textContent=transfer.querySelector("strong").textContent="0%";
        await sendFile(file,upload.signal);done++;
      }
      report("已上传 "+done+" 个文件。");
    }catch(err){
      report(upload.signal.aborted?"已取消上传，已完成 "+done+" 个文件。":
        "「"+files[done].name+"」上传失败。"+reason(err)+" 本批已完成 "+done+" 个文件。",!upload.signal.aborted);
    }finally{
      badge.textContent="";upload=null;transfer.hidden=true;
      await reload();rows.scrollTop=0;
    }
  }
  launch.addEventListener("click",()=>{
    overview.close();panel.showModal();
    if(!upload&&!deleting){search.value="";reload()}
  });
  el("shared-close").addEventListener("click",()=>panel.close());
  panel.addEventListener("close",()=>{drop.hidden=true;scheduleReads()});
  refresh.addEventListener("click",()=>{report("");reload()});
  search.addEventListener("input",()=>{render();rows.scrollTop=0});
  add.addEventListener("click",()=>pick.click());
  pick.addEventListener("change",()=>{const files=Array.from(pick.files);pick.value="";uploadFiles(files)});
  cancel.addEventListener("click",()=>{cancel.disabled=true;upload?.abort()});
  panel.addEventListener("dragover",event=>{
    if(!event.dataTransfer.types.includes("Files"))return;
    event.preventDefault();drop.hidden=add.disabled;
    event.dataTransfer.dropEffect=add.disabled?"none":"copy";
  });
  panel.addEventListener("dragleave",event=>{if(!panel.contains(event.relatedTarget))drop.hidden=true});
  panel.addEventListener("drop",event=>{
    event.preventDefault();drop.hidden=true;uploadFiles(Array.from(event.dataTransfer.files));
  });
}
// Instantiate the bundled lexers on first use. The project text is never
// executed or parsed as HTML, even when the file itself contains markup.
let projectHighlighter;
function syntaxEngine(){
  if(!projectHighlighter){
    /*
BSD 3-Clause License

Copyright (c) 2006, Ivan Sagalaev.
All rights reserved.

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are met:

* Redistributions of source code must retain the above copyright notice, this
  list of conditions and the following disclaimer.

* Redistributions in binary form must reproduce the above copyright notice,
  this list of conditions and the following disclaimer in the documentation
  and/or other materials provided with the distribution.

* Neither the name of the copyright holder nor the names of its
  contributors may be used to endorse or promote products derived from
  this software without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE
FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.

*/
var ProjectSyntax=(()=>{var Ee=Object.defineProperty;var Fn=Object.getOwnPropertyDescriptor;var jn=Object.getOwnPropertyNames;var Pn=Object.prototype.hasOwnProperty;var Un=(e,n)=>{for(var t in n)Ee(e,t,{get:n[t],enumerable:!0})},Gn=(e,n,t,i)=>{if(n&&typeof n=="object"||typeof n=="function")for(let s of jn(n))!Pn.call(e,s)&&s!==t&&Ee(e,s,{get:()=>n[s],enumerable:!(i=Fn(n,s))||i.enumerable});return e};var Zn=e=>Gn(Ee({},"__esModule",{value:!0}),e);var Wt={};Un(Wt,{default:()=>Ht});var pe=class{constructor(n){n.data===void 0&&(n.data={}),this.data=n.data,this.isMatchIgnored=!1}ignoreMatch(){this.isMatchIgnored=!0}};function je(e){return e.replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;").replace(/''/g,"&#x27;")}function te(e,...n){let t=Object.create(null);for(let i in e)t[i]=e[i];return n.forEach(i=>{for(let s in i)t[s]=i[s]}),t}function Pe(e){if(e===null||typeof e!="object"||Object.isFrozen(e))return e;Object.freeze(e);for(let n of Object.getOwnPropertyNames(e))Pe(e[n]);return e}var Se=e=>!!e.scope,we=class{constructor(n,t){this.buffer="",this.classPrefix=t.classPrefix,n.walk(this)}addText(n){this.buffer+=je(n)}openNode(n){if(!Se(n))return;let t=((i,{prefix:s})=>{if(i.startsWith("language:"))return i.replace("language:","language-");if(i.includes(".")){let a=i.split(".");return[`${s}${a.shift()}`,...a.map((c,r)=>`${c}${"_".repeat(r+1)}`)].join(" ")}return`${s}${i}`})(n.scope,{prefix:this.classPrefix});this.span(t)}closeNode(n){Se(n)&&(this.buffer+="</span>")}value(){return this.buffer}span(n){this.buffer+=`<span class="${n}">`}},Ce=(e={})=>{let n={children:[]};return Object.assign(n,e),n},Ne=class e{constructor(){this.rootNode=Ce(),this.stack=[this.rootNode]}get top(){return this.stack[this.stack.length-1]}get root(){return this.rootNode}add(n){this.top.children.push(n)}openNode(n){let t=Ce({scope:n});this.add(t),this.stack.push(t)}closeNode(){if(this.stack.length>1)return this.stack.pop()}closeAllNodes(){for(;this.closeNode(););}toJSON(){return JSON.stringify(this.rootNode,null,4)}walk(n){return this.constructor._walk(n,this.rootNode)}static _walk(n,t){return typeof t=="string"?n.addText(t):t.children&&(n.openNode(t),t.children.forEach(i=>this._walk(n,i)),n.closeNode(t)),n}static _collapse(n){typeof n!="string"&&n.children&&(n.children.every(t=>typeof t=="string")?n.children=[n.children.join("")]:n.children.forEach(t=>{e._collapse(t)}))}},xe=class extends Ne{constructor(n){super(),this.options=n}addText(n){n!==""&&this.add(n)}startScope(n){this.openNode(n)}endScope(){this.closeNode()}__addSublanguage(n,t){let i=n.root;t&&(i.scope="language:"+t),this.add(i)}toHTML(){return new we(this,this.options).value()}finalize(){return this.closeAllNodes(),!0}};function de(e){return e?typeof e=="string"?e:e.source:null}function Ue(e){return re("(?=",e,")")}function Kn(e){return re("(?:",e,")*")}function qn(e){return re("(?:",e,")?")}function re(...e){return e.map(n=>de(n)).join("")}function he(...e){return"("+((t=>{let i=t[t.length-1];return typeof i=="object"&&i.constructor===Object?(t.splice(t.length-1,1),i):{}})(e).capture?"":"?:")+e.map(t=>de(t)).join("|")+")"}function Ge(e){return RegExp(e.toString()+"|").exec("").length-1}var Hn=RegExp(he(/\[(?:[^\\\]]|\\.)*\]/,/\(\?<(?![=!])[^>]+>/,/\(\?''[^'']+''/,/\(\??/,/\\([1-9][0-9]*)/,/\\./));function ke(e,{joinWith:n}){let t=0;return e.map(i=>{t+=1;let s=t,a=de(i),c="";for(;a.length>0;){let r=Hn.exec(a);if(!r){c+=a;break}c+=a.substring(0,r.index),a=a.substring(r.index+r[0].length),r[0][0]==="\\"&&r[1]?c+="\\"+(Number(r[1])+s):(c+=r[0],(r[0]==="("||/^\(\?[<'']/.test(r[0]))&&t++)}return c}).map(i=>`(${i})`).join(n)}var Te="[a-zA-Z]\\w*",ve="[a-zA-Z_]\\w*",Re="\\b\\d+(\\.\\d+)?",De="(-?)(\\b0[xX][a-fA-F0-9]+|(\\b\\d+(\\.\\d*)?|\\.\\d+)([eE][-+]?\\d+)?)",Ie="\\b(0b[01]+)",le={begin:"\\\\[\\s\\S]",relevance:0},Wn={scope:"string",begin:"''",end:"''",illegal:"\\n",contains:[le]},Xn={scope:"string",begin:''"'',end:''"'',illegal:"\\n",contains:[le]},fe=(e,n,t={})=>{let i=te({scope:"comment",begin:e,end:n,contains:[]},t);i.contains.push({scope:"doctag",begin:"[ ]*(?=(TODO|FIXME|NOTE|BUG|OPTIMIZE|HACK|XXX):)",end:/(TODO|FIXME|NOTE|BUG|OPTIMIZE|HACK|XXX):/,excludeBegin:!0,relevance:0});let s=he("I","a","is","so","us","to","at","if","in","it","on",/[A-Za-z]+[''](d|ve|re|ll|t|s|n)/,/[A-Za-z]+[-][a-z]+/,/[A-Za-z][a-z]{2,}/);return i.contains.push({begin:re(/[ ]+/,"(",s,/[.]?[:]?([.][ ]|[ ])/,"){3}")}),i},Qn=fe("//","$"),Vn=fe("/\\*","\\*/"),Jn=fe("#","$"),be=Object.freeze({__proto__:null,APOS_STRING_MODE:Wn,BACKSLASH_ESCAPE:le,BINARY_NUMBER_MODE:{scope:"number",begin:Ie,relevance:0},BINARY_NUMBER_RE:Ie,COMMENT:fe,C_BLOCK_COMMENT_MODE:Vn,C_LINE_COMMENT_MODE:Qn,C_NUMBER_MODE:{scope:"number",begin:De,relevance:0},C_NUMBER_RE:De,END_SAME_AS_BEGIN:e=>Object.assign(e,{"on:begin":(n,t)=>{t.data._beginMatch=n[1]},"on:end":(n,t)=>{t.data._beginMatch!==n[1]&&t.ignoreMatch()}}),HASH_COMMENT_MODE:Jn,IDENT_RE:Te,MATCH_NOTHING_RE:/\b\B/,METHOD_GUARD:{begin:"\\.\\s*"+ve,relevance:0},NUMBER_MODE:{scope:"number",begin:Re,relevance:0},NUMBER_RE:Re,PHRASAL_WORDS_MODE:{begin:/\b(a|an|the|are|I''m|isn''t|don''t|doesn''t|won''t|but|just|should|pretty|simply|enough|gonna|going|wtf|so|such|will|you|your|they|like|more)\b/},QUOTE_STRING_MODE:Xn,REGEXP_MODE:{scope:"regexp",begin:/\/(?=[^/\n]*\/)/,end:/\/[gimuy]*/,contains:[le,{begin:/\[/,end:/\]/,relevance:0,contains:[le]}]},RE_STARTERS_RE:"!|!=|!==|%|%=|&|&&|&=|\\*|\\*=|\\+|\\+=|,|-|-=|/=|/|:|;|<<|<<=|<=|<|===|==|=|>>>=|>>=|>=|>>>|>>|>|\\?|\\[|\\{|\\(|\\^|\\^=|\\||\\|=|\\|\\||~",SHEBANG:(e={})=>{let n=/^#![ ]*\//;return e.binary&&(e.begin=re(n,/.*\b/,e.binary,/\b.*/)),te({scope:"meta",begin:n,end:/$/,relevance:0,"on:begin":(t,i)=>{t.index!==0&&i.ignoreMatch()}},e)},TITLE_MODE:{scope:"title",begin:Te,relevance:0},UNDERSCORE_IDENT_RE:ve,UNDERSCORE_TITLE_MODE:{scope:"title",begin:ve,relevance:0}});function Yn(e,n){e.input[e.index-1]==="."&&n.ignoreMatch()}function et(e,n){e.className!==void 0&&(e.scope=e.className,delete e.className)}function nt(e,n){n&&e.beginKeywords&&(e.begin="\\b("+e.beginKeywords.split(" ").join("|")+")(?!\\.)(?=\\b|\\s)",e.__beforeBegin=Yn,e.keywords=e.keywords||e.beginKeywords,delete e.beginKeywords,e.relevance===void 0&&(e.relevance=0))}function tt(e,n){Array.isArray(e.illegal)&&(e.illegal=he(...e.illegal))}function at(e,n){if(e.match){if(e.begin||e.end)throw Error("begin & end are not supported with match");e.begin=e.match,delete e.match}}function it(e,n){e.relevance===void 0&&(e.relevance=1)}var rt=(e,n)=>{if(!e.beforeMatch)return;if(e.starts)throw Error("beforeMatch cannot be used with starts");let t=Object.assign({},e);Object.keys(e).forEach(i=>{delete e[i]}),e.keywords=t.keywords,e.begin=re(t.beforeMatch,Ue(t.begin)),e.starts={relevance:0,contains:[Object.assign(t,{endsParent:!0})]},e.relevance=0,delete t.beforeMatch},st=["of","and","for","in","not","or","if","then","parent","list","value"];function Ze(e,n,t="keyword"){let i=Object.create(null);return typeof e=="string"?s(t,e.split(" ")):Array.isArray(e)?s(t,e):Object.keys(e).forEach(a=>{Object.assign(i,Ze(e[a],n,a))}),i;function s(a,c){n&&(c=c.map(r=>r.toLowerCase())),c.forEach(r=>{let g=r.split("|");i[g[0]]=[a,ot(g[0],g[1])]})}}function ot(e,n){return n?Number(n):(t=>st.includes(t.toLowerCase()))(e)?0:1}var Le={},ie=e=>{console.error(e)},Be=(e,...n)=>{console.log("WARN: "+e,...n)},se=(e,n)=>{Le[`${e}/${n}`]||(console.log(`Deprecated as of ${e}. ${n}`),Le[`${e}/${n}`]=!0)},me=Error();function ze(e,n,{key:t}){let i=0,s=e[t],a={},c={};for(let r=1;r<=n.length;r++)c[r+i]=s[r],a[r+i]=!0,i+=Ge(n[r-1]);e[t]=c,e[t]._emit=a,e[t]._multi=!0}function ct(e){(n=>{n.scope&&typeof n.scope=="object"&&n.scope!==null&&(n.beginScope=n.scope,delete n.scope)})(e),typeof e.beginScope=="string"&&(e.beginScope={_wrap:e.beginScope}),typeof e.endScope=="string"&&(e.endScope={_wrap:e.endScope}),(n=>{if(Array.isArray(n.begin)){if(n.skip||n.excludeBegin||n.returnBegin)throw ie("skip, excludeBegin, returnBegin not compatible with beginScope: {}"),me;if(typeof n.beginScope!="object"||n.beginScope===null)throw ie("beginScope must be object"),me;ze(n,n.begin,{key:"beginScope"}),n.begin=ke(n.begin,{joinWith:""})}})(e),(n=>{if(Array.isArray(n.end)){if(n.skip||n.excludeEnd||n.returnEnd)throw ie("skip, excludeEnd, returnEnd not compatible with endScope: {}"),me;if(typeof n.endScope!="object"||n.endScope===null)throw ie("endScope must be object"),me;ze(n,n.end,{key:"endScope"}),n.end=ke(n.end,{joinWith:""})}})(e)}function lt(e){function n(s,a){return RegExp(de(s),"m"+(e.case_insensitive?"i":"")+(e.unicodeRegex?"u":"")+(a?"g":""))}class t{constructor(){this.matchIndexes={},this.regexes=[],this.matchAt=1,this.position=0}addRule(a,c){c.position=this.position++,this.matchIndexes[this.matchAt]=c,this.regexes.push([c,a]),this.matchAt+=Ge(a)+1}compile(){this.regexes.length===0&&(this.exec=()=>null);let a=this.regexes.map(c=>c[1]);this.matcherRe=n(ke(a,{joinWith:"|"}),!0),this.lastIndex=0}exec(a){this.matcherRe.lastIndex=this.lastIndex;let c=this.matcherRe.exec(a);if(!c)return null;let r=c.findIndex((o,d)=>d>0&&o!==void 0),g=this.matchIndexes[r];return c.splice(0,r),Object.assign(c,g)}}class i{constructor(){this.rules=[],this.multiRegexes=[],this.count=0,this.lastIndex=0,this.regexIndex=0}getMatcher(a){if(this.multiRegexes[a])return this.multiRegexes[a];let c=new t;return this.rules.slice(a).forEach(([r,g])=>c.addRule(r,g)),c.compile(),this.multiRegexes[a]=c,c}resumingScanAtSamePosition(){return this.regexIndex!==0}considerAll(){this.regexIndex=0}addRule(a,c){this.rules.push([a,c]),c.type==="begin"&&this.count++}exec(a){let c=this.getMatcher(this.regexIndex);c.lastIndex=this.lastIndex;let r=c.exec(a);if(this.resumingScanAtSamePosition()&&!(r&&r.index===this.lastIndex)){let g=this.getMatcher(0);g.lastIndex=this.lastIndex+1,r=g.exec(a)}return r&&(this.regexIndex+=r.position+1,this.regexIndex===this.count&&this.considerAll()),r}}if(e.compilerExtensions||(e.compilerExtensions=[]),e.contains&&e.contains.includes("self"))throw Error("ERR: contains `self` is not supported at the top-level of a language.  See documentation.");return e.classNameAliases=te(e.classNameAliases||{}),(function s(a,c){let r=a;if(a.isCompiled)return r;[et,at,ct,rt].forEach(o=>o(a,c)),e.compilerExtensions.forEach(o=>o(a,c)),a.__beforeBegin=null,[nt,tt,it].forEach(o=>o(a,c)),a.isCompiled=!0;let g=null;return typeof a.keywords=="object"&&a.keywords.$pattern&&(a.keywords=Object.assign({},a.keywords),g=a.keywords.$pattern,delete a.keywords.$pattern),g=g||/\w+/,a.keywords&&(a.keywords=Ze(a.keywords,e.case_insensitive)),r.keywordPatternRe=n(g,!0),c&&(a.begin||(a.begin=/\B|\b/),r.beginRe=n(r.begin),a.end||a.endsWithParent||(a.end=/\B|\b/),a.end&&(r.endRe=n(r.end)),r.terminatorEnd=de(r.end)||"",a.endsWithParent&&c.terminatorEnd&&(r.terminatorEnd+=(a.end?"|":"")+c.terminatorEnd)),a.illegal&&(r.illegalRe=n(a.illegal)),a.contains||(a.contains=[]),a.contains=[].concat(...a.contains.map(o=>(d=>(d.variants&&!d.cachedVariants&&(d.cachedVariants=d.variants.map(m=>te(d,{variants:null},m))),d.cachedVariants?d.cachedVariants:Ke(d)?te(d,{starts:d.starts?te(d.starts):null}):Object.isFrozen(d)?te(d):d))(o==="self"?a:o))),a.contains.forEach(o=>{s(o,r)}),a.starts&&s(a.starts,c),r.matcher=(o=>{let d=new i;return o.contains.forEach(m=>d.addRule(m.begin,{rule:m,type:"begin"})),o.terminatorEnd&&d.addRule(o.terminatorEnd,{type:"end"}),o.illegal&&d.addRule(o.illegal,{type:"illegal"}),d})(r),r})(e)}function Ke(e){return!!e&&(e.endsWithParent||Ke(e.starts))}var Oe=class extends Error{constructor(n,t){super(n),this.name="HTMLInjectionError",this.html=t}},ye=je,$e=te,Fe=Symbol("nomatch"),qe=e=>{let n=Object.create(null),t=Object.create(null),i=[],s=!0,a="Could not find the language ''{}'', did you forget to load/include a language module?",c={disableAutodetect:!0,name:"Plain text",contains:[]},r={ignoreUnescapedHTML:!1,throwUnescapedHTML:!1,noHighlightRe:/^(no-?highlight)$/i,languageDetectRe:/\blang(?:uage)?-([\w-]+)\b/i,classPrefix:"hljs-",cssSelector:"pre code",languages:null,__emitter:xe};function g(u){return r.noHighlightRe.test(u)}function o(u,f,N){let k="",E="";typeof f=="object"?(k=u,N=f.ignoreIllegals,E=f.language):(se("10.7.0","highlight(lang, code, ...args) has been deprecated."),se("10.7.0",`Please use highlight(code, options) instead.
https://github.com/highlightjs/highlight.js/issues/2277`),E=u,k=f),N===void 0&&(N=!0);let A={code:k,language:E};w("before:highlight",A);let C=A.result?A.result:d(A.language,A.code,N);return C.code=A.code,w("after:highlight",C),C}function d(u,f,N,k){let E=Object.create(null);function A(y,x){return y.keywords[x]}function C(){if(!O.keywords)return void $.addText(T);let y=0;O.keywordPatternRe.lastIndex=0;let x=O.keywordPatternRe.exec(T),z="";for(;x;){z+=T.substring(y,x.index);let R=Z.case_insensitive?x[0].toLowerCase():x[0],j=A(O,R);if(j){let[I,V]=j;if($.addText(z),z="",E[R]=(E[R]||0)+1,E[R]<=7&&(H+=V),I.startsWith("_"))z+=x[0];else{let ne=Z.classNameAliases[I]||I;M(x[0],ne)}}else z+=x[0];y=O.keywordPatternRe.lastIndex,x=O.keywordPatternRe.exec(T)}z+=T.substring(y),$.addText(z)}function D(){O.subLanguage!=null?(()=>{if(T==="")return;let y=null;if(typeof O.subLanguage=="string"){if(!n[O.subLanguage])return void $.addText(T);y=d(O.subLanguage,T,!0,X[O.subLanguage]),X[O.subLanguage]=y._top}else y=m(T,O.subLanguage.length?O.subLanguage:null);O.relevance>0&&(H+=y.relevance),$.__addSublanguage(y._emitter,y.language)})():C(),T=""}function M(y,x){y!==""&&($.startScope(x),$.addText(y),$.endScope())}function L(y,x){let z=1,R=x.length-1;for(;z<=R;){if(!y._emit[z]){z++;continue}let j=Z.classNameAliases[y[z]]||y[z],I=x[z];j?M(I,j):(T=I,C(),T=""),z++}}function P(y,x){return y.scope&&typeof y.scope=="string"&&$.openNode(Z.classNameAliases[y.scope]||y.scope),y.beginScope&&(y.beginScope._wrap?(M(T,Z.classNameAliases[y.beginScope._wrap]||y.beginScope._wrap),T=""):y.beginScope._multi&&(L(y.beginScope,x),T="")),B.push(y),O=y,O}function q(y,x,z){let R=B[y],j=((I,V)=>{let ne=I&&I.exec(V);return ne&&ne.index===0})(R.endRe,z);if(j){if(R["on:end"]){let I=new pe(R);R["on:end"](x,I),I.isMatchIgnored&&(j=!1)}if(j){for(;B[y].endsParent&&y>0;)y--;return y}}return R.endsWithParent&&y>0?q(y-1,x,z):null}function ae(y){return O.matcher.regexIndex===0?(T+=y[0],1):(ee=!0,0)}function W(y){let x=y[0],z=f.substring(y.index),R=q(B.length-1,y,z);if(R===null)return Fe;let j=B[R],I=O;for(O.endScope&&O.endScope._wrap?(D(),M(x,O.endScope._wrap)):O.endScope&&O.endScope._multi?(D(),L(O.endScope,y)):I.skip?T+=x:(I.returnEnd||I.excludeEnd||(T+=x),D(),I.excludeEnd&&(T=x));B.length>R;)O.scope&&$.closeNode(),O.skip||O.subLanguage||(H+=O.relevance),B.pop(),O=B[B.length-1];return j.starts&&P(j.starts,y),I.returnEnd?0:x.length}let G={};function Y(y,x){let z=x&&x[0];if(T+=y,z==null)return D(),0;if(G.type==="begin"&&x.type==="end"&&G.index===x.index&&z===""){if(T+=f.slice(x.index,x.index+1),!s){let R=Error(`0 width match regex (${u})`);throw R.languageName=u,R.badRule=G.rule,R}return 1}if(G=x,x.type==="begin")return(R=>{let j=R[0],I=R.rule,V=new pe(I),ne=[I.__beforeBegin,I["on:begin"]];for(let oe of ne)if(oe&&(oe(R,V),V.isMatchIgnored))return ae(j);return I.skip?T+=j:(I.excludeBegin&&(T+=j),D(),I.returnBegin||I.excludeBegin||(T=j)),P(I,R),I.returnBegin?0:j.length})(x);if(x.type==="illegal"&&!N){let R=Error(''Illegal lexeme "''+z+''" for mode "''+(O.scope||"<unnamed>")+''"'');throw R.mode=O,R}if(x.type==="end"){let R=W(x);if(R!==Fe)return R}if(x.type==="illegal"&&z==="")return x.index===f.length||(T+=`
`),1;if(Q>1e5&&Q>3*x.index)throw Error("potential infinite loop, way more iterations than matches");return T+=z,z.length}let Z=b(u);if(!Z)throw ie(a.replace("{}",u)),Error(''Unknown language: "''+u+''"'');let J=lt(Z),U="",B=k?k.slice():[J],O=B[B.length-1],X={},$=new r.__emitter(r);(()=>{for(let y=1;y<B.length;y++){let x=B[y].scope;x&&$.openNode(x)}})();let T="",H=0,K=0,Q=0,ee=!1;try{if(Z.__emitTokens)Z.__emitTokens(f,$);else{for(O.matcher.considerAll();;){Q++,ee?ee=!1:O.matcher.considerAll(),O.matcher.lastIndex=K;let y=O.matcher.exec(f);if(!y)break;let x=Y(f.substring(K,y.index),y);K=y.index+x}Y(f.substring(K))}return $.finalize(),U=$.toHTML(),{language:u,value:U,relevance:H,illegal:!1,_emitter:$,_top:B}}catch(y){if(y.message&&y.message.includes("Illegal"))return{language:u,value:ye(f),illegal:!0,relevance:0,_illegalBy:{message:y.message,index:K,context:f.slice(K-100,K+100),mode:y.mode,resultSoFar:U},_emitter:$};if(s)return{language:u,value:ye(f),illegal:!1,relevance:0,errorRaised:y,_emitter:$,_top:B};throw y}}function m(u,f){f=f||r.languages||Object.keys(n);let N=(M=>{let L={value:ye(M),illegal:!1,relevance:0,_top:[c],_emitter:new r.__emitter(r)};return L._emitter.addText(M),L})(u),k=f.filter(b).filter(v).map(M=>d(M,u,!1));k.unshift(N);let E=k.sort((M,L)=>{if(M.relevance!==L.relevance)return L.relevance-M.relevance;if(M.language&&L.language){if(b(M.language).supersetOf===L.language)return 1;if(b(L.language).supersetOf===M.language)return-1}return 0}),[A,C]=E,D=A;return D.secondBest=C,D}function l(u){let f=null,N=(A=>{let C=A.className+" ";C+=A.parentNode?A.parentNode.className:"";let D=r.languageDetectRe.exec(C);if(D){let M=b(D[1]);return M||(Be(a.replace("{}",D[1])),Be("Falling back to no-highlight mode for this block.",A)),M?D[1]:"no-highlight"}return C.split(/\s+/).find(M=>g(M)||b(M))})(u);if(g(N))return;if(w("before:highlightElement",{el:u,language:N}),u.dataset.highlighted)return void console.log("Element previously highlighted. To highlight again, first unset `dataset.highlighted`.",u);if(u.children.length>0&&(r.ignoreUnescapedHTML||(console.warn("One of your code blocks includes unescaped HTML. This is a potentially serious security risk."),console.warn("https://github.com/highlightjs/highlight.js/wiki/security"),console.warn("The element with unescaped HTML:"),console.warn(u)),r.throwUnescapedHTML))throw new Oe("One of your code blocks includes unescaped HTML.",u.innerHTML);f=u;let k=f.textContent,E=N?o(k,{language:N,ignoreIllegals:!0}):m(k);u.innerHTML=E.value,u.dataset.highlighted="yes",((A,C,D)=>{let M=C&&t[C]||D;A.classList.add("hljs"),A.classList.add("language-"+M)})(u,N,E.language),u.result={language:E.language,re:E.relevance,relevance:E.relevance},E.secondBest&&(u.secondBest={language:E.secondBest.language,relevance:E.secondBest.relevance}),w("after:highlightElement",{el:u,result:E,text:k})}let p=!1;function h(u){let f=u&&u.root||document;if(f===document&&document.readyState==="loading")return p||window.addEventListener("DOMContentLoaded",()=>{h(u)},!1),void(p=!0);f.querySelectorAll(r.cssSelector).forEach(l)}function b(u){return u=(u||"").toLowerCase(),n[u]||n[t[u]]}function _(u,{languageName:f}){typeof u=="string"&&(u=[u]),u.forEach(N=>{t[N.toLowerCase()]=f})}function v(u){let f=b(u);return f&&!f.disableAutodetect}function w(u,f){let N=u;i.forEach(k=>{k[N]&&k[N](f)})}Object.assign(e,{highlight:o,highlightAuto:m,highlightAll:h,highlightElement:l,highlightBlock:u=>(se("10.7.0","highlightBlock will be removed entirely in v12.0"),se("10.7.0","Please use highlightElement now."),l(u)),configure:u=>{r=$e(r,u)},initHighlighting:()=>{h(),se("10.6.0","initHighlighting() deprecated.  Use highlightAll() now.")},initHighlightingOnLoad:()=>{h(),se("10.6.0","initHighlightingOnLoad() deprecated.  Use highlightAll() now.")},registerLanguage:(u,f)=>{let N=null;try{N=f(e)}catch(k){if(ie("Language definition for ''{}'' could not be registered.".replace("{}",u)),!s)throw k;ie(k),N=c}N.name||(N.name=u),n[u]=N,N.rawDefinition=f.bind(null,e),N.aliases&&_(N.aliases,{languageName:u})},unregisterLanguage:u=>{delete n[u];for(let f of Object.keys(t))t[f]===u&&delete t[f]},listLanguages:()=>Object.keys(n),getLanguage:b,registerAliases:_,autoDetection:v,inherit:$e,addPlugin:u=>{(f=>{f["before:highlightBlock"]&&!f["before:highlightElement"]&&(f["before:highlightElement"]=N=>{f["before:highlightBlock"](Object.assign({block:N.el},N))}),f["after:highlightBlock"]&&!f["after:highlightElement"]&&(f["after:highlightElement"]=N=>{f["after:highlightBlock"](Object.assign({block:N.el},N))})})(u),i.push(u)},removePlugin:u=>{let f=i.indexOf(u);f!==-1&&i.splice(f,1)}}),e.debugMode=()=>{s=!1},e.safeMode=()=>{s=!0},e.versionString="11.13.0",e.regex={concat:re,lookahead:Ue,either:he,optional:qn,anyNumberOfTimes:Kn};for(let u in be)typeof be[u]=="object"&&Pe(be[u]);return Object.assign(e,be),e},S=qe({});S.newInstance=()=>qe({});var dt=(()=>{"use strict";return e=>{let n=e.regex,t=n.concat(/[\p{L}_]/u,n.optional(/[\p{L}0-9_.-]*:/u),/[\p{L}0-9_.-]*/u),i={className:"symbol",begin:/&[a-z]+;|&#[0-9]+;|&#x[a-f0-9]+;/},s={begin:/\s/,contains:[{className:"keyword",begin:/#?[a-z_][a-z1-9_-]+/,illegal:/\n/}]},a=e.inherit(s,{begin:/\(/,end:/\)/}),c=e.inherit(e.APOS_STRING_MODE,{className:"string"}),r=e.inherit(e.QUOTE_STRING_MODE,{className:"string"}),g={endsWithParent:!0,illegal:/</,relevance:0,contains:[{className:"attr",begin:/[\p{L}0-9._:-]+/u,relevance:0},{begin:/=\s*/,relevance:0,contains:[{className:"string",endsParent:!0,variants:[{begin:/"/,end:/"/,contains:[i]},{begin:/''/,end:/''/,contains:[i]},{begin:/[^\s"''=<>`]+/}]}]}]};return{name:"HTML, XML",aliases:["html","xhtml","rss","atom","xjb","xsd","xsl","plist","wsf","svg"],case_insensitive:!0,unicodeRegex:!0,contains:[{className:"meta",begin:/<![a-z]/,end:/>/,relevance:10,contains:[s,r,c,a,{begin:/\[/,end:/\]/,contains:[{className:"meta",begin:/<![a-z]/,end:/>/,contains:[s,a,r,c]}]}]},e.COMMENT(/<!--/,/-->/,{relevance:10}),{begin:/<!\[CDATA\[/,end:/\]\]>/,relevance:10},i,{className:"meta",end:/\?>/,variants:[{begin:/<\?xml/,relevance:10,contains:[r]},{begin:/<\?[a-z][a-z0-9]+/}]},{className:"tag",begin:/<style(?=\s|>)/,end:/>/,keywords:{name:"style"},contains:[g],starts:{end:/<\/style>/,returnEnd:!0,subLanguage:"css"}},{className:"tag",begin:/<script(?=\s|>)/,end:/>/,keywords:{name:"script"},contains:[g],starts:{end:/<\/script>/,returnEnd:!0,subLanguage:"javascript"}},{className:"tag",begin:/<>|<\/>/},{className:"tag",begin:n.concat(/</,n.lookahead(n.concat(t,n.either(/\/>/,/>/,/\s/)))),end:/\/?>/,contains:[{className:"name",begin:t,relevance:0,starts:g}]},{className:"tag",begin:n.concat(/<\//,n.lookahead(n.concat(t,/>/))),contains:[{className:"name",begin:t,relevance:0},{begin:/>/,relevance:0,endsParent:!0}]}]}}})(),He=dt;var gt=(()=>{"use strict";let e="\\\\(?:[\\da-fA-F]{6}(?=[\\da-fA-F])|[\\da-fA-F]{1,6}(?![\\da-fA-F]) ?|[^\\da-fA-F\\r\\n])",n=(l,p)=>"(?:"+l+"|"+e+")(?:"+p+"|"+e+")*",t=["svmin","svmax","lvmin","lvmax","dvmin","dvmax","cqmin","cqmax","vmin","vmax","dpcm","dppx","grad","turn","svw","svh","svi","svb","lvw","lvh","lvi","lvb","dvw","dvh","dvi","dvb","cqw","cqh","cqi","cqb","rem","dpi","kHz","deg","rad","em","ex","ch","vw","vh","vi","vb","cm","mm","in","pt","pc","px","Hz","ms","%","s"],i=["a","abbr","address","article","aside","audio","b","blockquote","body","button","canvas","caption","cite","code","dd","del","details","dfn","div","dl","dt","em","fieldset","figcaption","figure","footer","form","h1","h2","h3","h4","h5","h6","header","hgroup","html","i","iframe","img","input","ins","kbd","label","legend","li","main","mark","menu","nav","object","ol","optgroup","option","p","picture","q","quote","samp","section","select","source","span","strong","summary","sup","table","tbody","td","textarea","tfoot","th","thead","time","tr","ul","var","video","defs","g","marker","mask","pattern","svg","switch","symbol","feBlend","feColorMatrix","feComponentTransfer","feComposite","feConvolveMatrix","feDiffuseLighting","feDisplacementMap","feFlood","feGaussianBlur","feImage","feMerge","feMorphology","feOffset","feSpecularLighting","feTile","feTurbulence","linearGradient","radialGradient","stop","circle","ellipse","image","line","path","polygon","polyline","rect","text","use","textPath","tspan","foreignObject","clipPath"],s=(l,p,{lineComments:h=!1,selectorInterpolation:b}={})=>{let _=l.regex,v=h?[l.C_BLOCK_COMMENT_MODE,l.C_LINE_COMMENT_MODE]:[l.C_BLOCK_COMMENT_MODE],w=n("[a-zA-Z_-]","[a-zA-Z0-9_-]"),u=n("[a-zA-Z0-9_-]","[a-zA-Z0-9_-]"),f={begin:/\(/,end:/\)/,contains:[...v,p.ATTRIBUTE_SELECTOR_MODE,...b?[b]:[],{match:_.concat(/\./,w),scope:"selector-class"},{match:_.concat(/#/,u),scope:"selector-id"},{match:_.concat(/::?/,"(?:"+m.join("|")+")",/(?![\w-])/),scope:"selector-pseudo"},"self"]};return{begin:/@scope(?!\s*(?::|\[|\(\s*\)))(?=[\s({]|\/\*|$)/,beginScope:"keyword",end:/(?=[{};])/,keywords:{$pattern:/[a-z-]+/,keyword:"to"},contains:[...v,f]}},a=["any-hover","any-pointer","aspect-ratio","color","color-gamut","color-index","device-aspect-ratio","device-height","device-width","display-mode","dynamic-range","forced-colors","grid","height","hover","inverted-colors","monochrome","orientation","overflow-block","overflow-inline","pointer","prefers-color-scheme","prefers-contrast","prefers-reduced-data","prefers-reduced-motion","prefers-reduced-transparency","resolution","scan","scripting","update","video-dynamic-range","width","min-width","max-width","min-height","max-height"].sort().reverse(),c=["active","any-link","blank","checked","current","default","defined","dir","disabled","drop","empty","enabled","first","first-child","first-of-type","fullscreen","future","focus","focus-visible","focus-within","has","host","host-context","hover","indeterminate","in-range","invalid","is","lang","last-child","last-of-type","left","link","local-link","not","nth-child","nth-col","nth-last-child","nth-last-col","nth-last-of-type","nth-of-type","only-child","only-of-type","optional","out-of-range","past","placeholder-shown","read-only","read-write","required","right","root","scope","target","target-within","user-invalid","valid","visited","where"].sort().reverse(),r=["checkmark","details-content","file-selector-button","picker","picker-icon","after","backdrop","before","cue","cue-region","first-letter","first-line","grammar-error","highlight","marker","part","placeholder","search-text","selection","slotted","spelling-error","target-text","view-transition","view-transition-group","view-transition-group-children","view-transition-image-pair","view-transition-old","view-transition-new"].sort().reverse(),g=["accent-color","align-content","align-items","align-self","alignment-baseline","all","anchor-name","anchor-scope","animation","animation-composition","animation-delay","animation-direction","animation-duration","animation-fill-mode","animation-iteration-count","animation-name","animation-play-state","animation-range","animation-range-end","animation-range-start","animation-timeline","animation-timing-function","appearance","aspect-ratio","backdrop-filter","backface-visibility","background","background-attachment","background-blend-mode","background-clip","background-color","background-image","background-origin","background-position","background-position-x","background-position-y","background-repeat","background-size","baseline-shift","block-size","border","border-block","border-block-color","border-block-end","border-block-end-color","border-block-end-style","border-block-end-width","border-block-start","border-block-start-color","border-block-start-style","border-block-start-width","border-block-style","border-block-width","border-bottom","border-bottom-color","border-bottom-left-radius","border-bottom-right-radius","border-bottom-style","border-bottom-width","border-collapse","border-color","border-end-end-radius","border-end-start-radius","border-image","border-image-outset","border-image-repeat","border-image-slice","border-image-source","border-image-width","border-inline","border-inline-color","border-inline-end","border-inline-end-color","border-inline-end-style","border-inline-end-width","border-inline-start","border-inline-start-color","border-inline-start-style","border-inline-start-width","border-inline-style","border-inline-width","border-left","border-left-color","border-left-style","border-left-width","border-radius","border-right","border-right-color","border-right-style","border-right-width","border-spacing","border-start-end-radius","border-start-start-radius","border-style","border-top","border-top-color","border-top-left-radius","border-top-right-radius","border-top-style","border-top-width","border-width","bottom","box-align","box-decoration-break","box-direction","box-flex","box-flex-group","box-lines","box-ordinal-group","box-orient","box-pack","box-shadow","box-sizing","break-after","break-before","break-inside","caption-side","caret-color","clear","clip","clip-path","clip-rule","color","color-interpolation","color-interpolation-filters","color-profile","color-rendering","color-scheme","column-count","column-fill","column-gap","column-rule","column-rule-color","column-rule-style","column-rule-width","column-span","column-width","columns","contain","contain-intrinsic-block-size","contain-intrinsic-height","contain-intrinsic-inline-size","contain-intrinsic-size","contain-intrinsic-width","container","container-name","container-type","content","content-visibility","corner-bottom-left-shape","corner-bottom-right-shape","corner-shape","corner-top-left-shape","corner-top-right-shape","counter-increment","counter-reset","counter-set","cue","cue-after","cue-before","cursor","cx","cy","direction","display","dominant-baseline","empty-cells","enable-background","field-sizing","fill","fill-opacity","fill-rule","filter","flex","flex-basis","flex-direction","flex-flow","flex-grow","flex-shrink","flex-wrap","float","flood-color","flood-opacity","flow","font","font-display","font-family","font-feature-settings","font-kerning","font-language-override","font-optical-sizing","font-palette","font-size","font-size-adjust","font-smooth","font-smoothing","font-stretch","font-style","font-synthesis","font-synthesis-position","font-synthesis-small-caps","font-synthesis-style","font-synthesis-weight","font-variant","font-variant-alternates","font-variant-caps","font-variant-east-asian","font-variant-emoji","font-variant-ligatures","font-variant-numeric","font-variant-position","font-variation-settings","font-weight","forced-color-adjust","gap","glyph-orientation-horizontal","glyph-orientation-vertical","grid","grid-area","grid-auto-columns","grid-auto-flow","grid-auto-rows","grid-column","grid-column-end","grid-column-start","grid-gap","grid-row","grid-row-end","grid-row-start","grid-template","grid-template-areas","grid-template-columns","grid-template-rows","hanging-punctuation","height","hyphenate-character","hyphenate-limit-chars","hyphens","icon","image-orientation","image-rendering","image-resolution","ime-mode","initial-letter","initial-letter-align","inline-size","inset","inset-area","inset-block","inset-block-end","inset-block-start","inset-inline","inset-inline-end","inset-inline-start","isolation","justify-content","justify-items","justify-self","kerning","left","letter-spacing","lighting-color","line-break","line-height","line-height-step","list-style","list-style-image","list-style-position","list-style-type","margin","margin-block","margin-block-end","margin-block-start","margin-bottom","margin-inline","margin-inline-end","margin-inline-start","margin-left","margin-right","margin-top","margin-trim","marker","marker-end","marker-mid","marker-start","marks","mask","mask-border","mask-border-mode","mask-border-outset","mask-border-repeat","mask-border-slice","mask-border-source","mask-border-width","mask-clip","mask-composite","mask-image","mask-mode","mask-origin","mask-position","mask-repeat","mask-size","mask-type","masonry-auto-flow","math-depth","math-shift","math-style","max-block-size","max-height","max-inline-size","max-width","min-block-size","min-height","min-inline-size","min-width","mix-blend-mode","nav-down","nav-index","nav-left","nav-right","nav-up","none","normal","object-fit","object-position","offset","offset-anchor","offset-distance","offset-path","offset-position","offset-rotate","opacity","order","orphans","outline","outline-color","outline-offset","outline-style","outline-width","overflow","overflow-anchor","overflow-block","overflow-clip-margin","overflow-inline","overflow-wrap","overflow-x","overflow-y","overlay","overscroll-behavior","overscroll-behavior-block","overscroll-behavior-inline","overscroll-behavior-x","overscroll-behavior-y","padding","padding-block","padding-block-end","padding-block-start","padding-bottom","padding-inline","padding-inline-end","padding-inline-start","padding-left","padding-right","padding-top","page","page-break-after","page-break-before","page-break-inside","paint-order","pause","pause-after","pause-before","perspective","perspective-origin","place-content","place-items","place-self","pointer-events","position","position-anchor","position-area","position-try","position-try-fallbacks","position-try-order","position-visibility","print-color-adjust","quotes","r","resize","rest","rest-after","rest-before","right","rotate","row-gap","ruby-align","ruby-position","scale","scroll-behavior","scroll-margin","scroll-margin-block","scroll-margin-block-end","scroll-margin-block-start","scroll-margin-bottom","scroll-margin-inline","scroll-margin-inline-end","scroll-margin-inline-start","scroll-margin-left","scroll-margin-right","scroll-margin-top","scroll-padding","scroll-padding-block","scroll-padding-block-end","scroll-padding-block-start","scroll-padding-bottom","scroll-padding-inline","scroll-padding-inline-end","scroll-padding-inline-start","scroll-padding-left","scroll-padding-right","scroll-padding-top","scroll-snap-align","scroll-snap-stop","scroll-snap-type","scroll-timeline","scroll-timeline-axis","scroll-timeline-name","scrollbar-color","scrollbar-gutter","scrollbar-width","shape-image-threshold","shape-margin","shape-outside","shape-rendering","speak","speak-as","src","stop-color","stop-opacity","stroke","stroke-dasharray","stroke-dashoffset","stroke-linecap","stroke-linejoin","stroke-miterlimit","stroke-opacity","stroke-width","tab-size","table-layout","text-align","text-align-all","text-align-last","text-anchor","text-combine-upright","text-decoration","text-decoration-color","text-decoration-line","text-decoration-skip","text-decoration-skip-ink","text-decoration-style","text-decoration-thickness","text-emphasis","text-emphasis-color","text-emphasis-position","text-emphasis-style","text-indent","text-justify","text-orientation","text-overflow","text-rendering","text-shadow","text-size-adjust","text-transform","text-underline-offset","text-underline-position","text-wrap","text-wrap-mode","text-wrap-style","timeline-scope","top","touch-action","transform","transform-box","transform-origin","transform-style","transition","transition-behavior","transition-delay","transition-duration","transition-property","transition-timing-function","translate","unicode-bidi","unicode-range","user-modify","user-select","vector-effect","vertical-align","view-timeline","view-timeline-axis","view-timeline-inset","view-timeline-name","view-transition-class","view-transition-group","view-transition-name","view-transition-scope","visibility","voice-balance","voice-duration","voice-family","voice-pitch","voice-range","voice-rate","voice-stress","voice-volume","white-space","white-space-collapse","widows","width","will-change","word-break","word-spacing","word-wrap","writing-mode","x","y","z-index","zoom"].sort().reverse(),o=["additive-symbols","fallback","negative","pad","prefix","range","speak-as","suffix","symbols","system"],d=(l,p,{lineComments:h=!1}={})=>{let b=l.regex,_=h?[l.C_BLOCK_COMMENT_MODE,l.C_LINE_COMMENT_MODE]:[l.C_BLOCK_COMMENT_MODE],v=/(?:[\t\n\f\r ]|\/\*(?:[^*]|\*(?!\/))*\*\/)/,w=n("[a-zA-Z_\\u0080-\\uffff-]","[a-zA-Z0-9_\\u0080-\\uffff-]"),u=[..._,l.QUOTE_STRING_MODE,l.APOS_STRING_MODE,p.CSS_NUMBER_MODE,p.FUNCTION_DISPATCH],f={begin:/\(/,end:/\)/,contains:[...u,"self"]};return{begin:b.concat(/@counter-style/,b.lookahead(b.concat(v,"+",w,v,"*",/\{/))),beginScope:"keyword",end:/\}/,contains:[..._,{begin:[/(?:^|[\s;{])/,b.either(...o),b.lookahead(b.concat(v,"*",/:/))],beginScope:{2:"attribute"},end:/(?=[;}])/,contains:[...u,f]}]}},m=c.concat(r).sort().reverse();return l=>{let p=l.regex,h=(v=>{let w=v.regex;return{IMPORTANT:{scope:"meta",begin:"!important"},BLOCK_COMMENT:v.C_BLOCK_COMMENT_MODE,HEXCOLOR:{scope:"number",begin:/#(([0-9a-fA-F]{3,4})|(([0-9a-fA-F]{2}){3,4}))\b/},UNICODE_RANGE:{scope:"number",begin:/\b[Uu]\+[0-9A-Fa-f][0-9A-Fa-f?]{0,5}(-[0-9A-Fa-f][0-9A-Fa-f]{0,5})?/},FUNCTION_DISPATCH:{className:"built_in",begin:/[\w-]+(?=\()/},URL_FUNCTION:{begin:[/\b(?:url|data-uri)\b/,/\(/],beginScope:{1:"built_in"},end:/\)|\n/,endsWithParent:!0,contains:[v.APOS_STRING_MODE,v.QUOTE_STRING_MODE,{scope:"string",begin:/[^)\s,''"{}]/,end:/(?=[)\s''"{}])/}]},ATTRIBUTE_SELECTOR_MODE:{scope:"selector-attr",begin:/\[/,end:/\]/,illegal:"$",contains:[v.APOS_STRING_MODE,v.QUOTE_STRING_MODE]},CSS_NUMBER_MODE:{scope:"number",begin:w.concat(v.NUMBER_RE,w.optional(w.either(...t)))},CSS_IDENTIFIER:{match:/[a-zA-Z_][a-zA-Z0-9_-]*|--[0-9][a-zA-Z0-9_-]*/,relevance:0},CSS_VARIABLE:{scope:"attr",match:/--[A-Za-z0-9_-]+/},KEYFRAME_POSITION:{match:[/(?:^|[\s,{}])/,/(?:from|to)(?=\s*(?:\/\*|\/\/|[{,]|$))/],scope:{2:"selector-tag"}}}})(l),b=n("[a-zA-Z-]","[a-zA-Z0-9_-]"),_=[l.APOS_STRING_MODE,l.QUOTE_STRING_MODE];return{name:"CSS",case_insensitive:!0,illegal:/[=|''\$]/,keywords:{keyframePosition:"from to"},classNameAliases:{keyframePosition:"selector-tag"},contains:[h.BLOCK_COMMENT,d(l,h),{begin:/-(webkit|moz|ms|o)-(?=[a-z])/},h.CSS_NUMBER_MODE,{className:"selector-id",begin:"#"+n("[A-Za-z0-9_-]","[A-Za-z0-9_-]"),relevance:0},{className:"selector-class",begin:"\\."+b,relevance:0},h.ATTRIBUTE_SELECTOR_MODE,{className:"selector-pseudo",variants:[{begin:":("+c.join("|")+")"},{begin:":(:)?("+r.join("|")+")"}]},h.CSS_VARIABLE,{className:"attribute",begin:"\\b("+g.join("|")+")\\b"},{begin:/:/,end:/[;}{]/,contains:[h.BLOCK_COMMENT,h.HEXCOLOR,h.IMPORTANT,h.CSS_NUMBER_MODE,h.UNICODE_RANGE,..._,h.URL_FUNCTION,h.FUNCTION_DISPATCH,h.CSS_IDENTIFIER]},s(l,h),{begin:p.lookahead(/@/),end:"[{;]",illegal:/:/,contains:[{className:"keyword",begin:/@-?\w[\w]*(-\w+)*/},{begin:/(?=[\s(/])/,endsWithParent:!0,excludeEnd:!0,keywords:{$pattern:/[a-z-]+/,keyword:"and or not only",attribute:a.join(" ")},contains:[h.BLOCK_COMMENT,{match:/\bselector(?=\()/,scope:"built_in"},{begin:/[a-z-]+(?=:)/,className:"attribute"},..._,h.CSS_NUMBER_MODE]}]},{className:"selector-tag",begin:"\\b("+i.join("|")+")\\b"}]}}})(),We=gt;var ut=(()=>{"use strict";let e="[A-Za-z$_][0-9A-Za-z$_]*",n=["as","in","of","if","for","while","finally","var","new","function","do","return","void","else","break","catch","instanceof","with","throw","case","default","try","switch","continue","typeof","delete","let","yield","const","class","debugger","async","await","static","import","from","export","extends","using"],t=["true","false","null","undefined","NaN","Infinity"],i=["Object","Function","Boolean","Symbol","Math","Date","Number","BigInt","String","RegExp","Array","Float32Array","Float64Array","Int8Array","Uint8Array","Uint8ClampedArray","Int16Array","Int32Array","Uint16Array","Uint32Array","BigInt64Array","BigUint64Array","Set","Map","WeakSet","WeakMap","ArrayBuffer","SharedArrayBuffer","Atomics","DataView","JSON","Promise","Generator","GeneratorFunction","AsyncFunction","Reflect","Proxy","Intl","WebAssembly"],s=["Error","EvalError","InternalError","RangeError","ReferenceError","SyntaxError","TypeError","URIError"],a=["setInterval","setTimeout","clearInterval","clearTimeout","require","exports","eval","isFinite","isNaN","parseFloat","parseInt","decodeURI","decodeURIComponent","encodeURI","encodeURIComponent","escape","unescape"],c=["arguments","this","super","console","window","document","localStorage","sessionStorage","module","self","global"],r=[].concat(a,i,s);return g=>{let o=g.regex,d=e,m={begin:/<[A-Za-z0-9\\._:-]+/,end:/\/[A-Za-z0-9\\._:-]+>|\/>/,isTrulyOpeningTag:(U,B)=>{let O=U[0].length+U.index,X=U.input[O];if(X==="<"||X===","||X==="[")return void B.ignoreMatch();let $;X===">"&&(((H,{after:K})=>{let Q="</"+H[0].slice(1);return H.input.indexOf(Q,K)!==-1})(U,{after:O})||B.ignoreMatch());let T=U.input.substring(O);(($=T.match(/^\s*=/))||($=T.match(/^\s+extends\s+/))&&$.index===0)&&B.ignoreMatch()}},l={$pattern:e,keyword:n,literal:t,built_in:r,"variable.language":c},p="[0-9](_?[0-9])*",h=`\\.(${p})`,b="0|[1-9](_?[0-9])*|0[0-7]*[89][0-9]*",_={className:"number",variants:[{begin:`(\\b(${b})((${h})|\\.)?|(${h}))[eE][+-]?(${p})\\b`},{begin:`\\b(${b})\\b((${h})\\b|\\.)?|(${h})\\b`},{begin:"\\b(0|[1-9](_?[0-9])*)n\\b"},{begin:"\\b0[xX][0-9a-fA-F](_?[0-9a-fA-F])*n?\\b"},{begin:"\\b0[bB][0-1](_?[0-1])*n?\\b"},{begin:"\\b0[oO][0-7](_?[0-7])*n?\\b"},{begin:"\\b0[0-7]+n?\\b"}],relevance:0},v={className:"subst",begin:"\\$\\{",end:"\\}",keywords:l,contains:[]},w={begin:".?html`",end:"",starts:{end:"`",returnEnd:!1,contains:[g.BACKSLASH_ESCAPE,v],subLanguage:"xml"}},u={begin:".?css`",end:"",starts:{end:"`",returnEnd:!1,contains:[g.BACKSLASH_ESCAPE,v],subLanguage:"css"}},f={begin:".?gql`",end:"",starts:{end:"`",returnEnd:!1,contains:[g.BACKSLASH_ESCAPE,v],subLanguage:"graphql"}},N={className:"string",begin:"`",end:"`",contains:[g.BACKSLASH_ESCAPE,v]},k={className:"comment",variants:[g.COMMENT(/\/\*\*(?!\/)/,"\\*/",{relevance:0,contains:[{begin:"(?=@[A-Za-z]+)",relevance:0,contains:[{className:"doctag",begin:"@[A-Za-z]+"},{className:"type",begin:"\\{",end:"\\}",excludeEnd:!0,excludeBegin:!0,relevance:0},{className:"variable",begin:d+"(?=\\s*(-)|$)",endsParent:!0,relevance:0},{begin:/(?=[^\n])\s/,relevance:0}]}]}),g.C_BLOCK_COMMENT_MODE,g.C_LINE_COMMENT_MODE]},E="("+g.RE_STARTERS_RE+"|\\b(case|return|throw)\\b)\\s*",A=[g.APOS_STRING_MODE,g.QUOTE_STRING_MODE,w,u,f,N,{match:/\$\d+/},_];v.contains=A.concat({begin:/\{/,end:/\}/,keywords:l,contains:["self",k,{match:/\+\+|--/,skip:!0},{begin:o.concat(E,/(?=\/)/),end:/(?=\S)/,keywords:"return throw case",contains:[k,g.inherit(g.REGEXP_MODE,{endsParent:!0})]}].concat(A)});let C=[].concat(k,v.contains),D=C.concat([{begin:/(\s*)\(/,end:/\)/,keywords:l,contains:["self"].concat(C)}]),M={className:"params",begin:/(\s*)\(/,end:/\)/,excludeBegin:!0,excludeEnd:!0,keywords:l,contains:D},L={variants:[{match:[/class/,/\s+/,d,/\s+/,/extends/,/\s+/,o.concat(d,"(",o.concat(/\./,d),")*")],scope:{1:"keyword",3:"title.class",5:"keyword",7:"title.class.inherited"}},{match:[/class/,/\s+/,d],scope:{1:"keyword",3:"title.class"}}]},P={relevance:0,match:o.either(/\bJSON/,/\b[A-Z][a-z]+([A-Z][a-z]*|\d[a-z]+|\d)*/,/\b[A-Z]{2,}([A-Z][a-z]+|\d)+([A-Z][a-z]*)*/,/\b[A-Z]{2,}[a-z]+([A-Z][a-z]+|\d)*([A-Z][a-z]*)*/),scope:"title.class",keywords:{_:[...i,...s]}},q={variants:[{match:[/function/,/\s+/,d,/(?=\s*\()/]},{match:[/function/,/\s*(?=\()/]}],className:{1:"keyword",3:"title.function"},label:"func.def",contains:[M],illegal:/%/},ae={match:o.concat(/\b/,(W=[...a,"super","import","await"].map(U=>U+"\\s*\\("),o.concat("(?!",W.join("|"),")")),d,o.lookahead(/\s*\(/)),className:"title.function",relevance:0};var W;let G={begin:o.concat(/\./,o.lookahead(o.concat(d,/(?![0-9A-Za-z$_(])/))),end:d,excludeBegin:!0,keywords:"prototype",className:"property",relevance:0},Y={match:[/get|set/,/\s+/,d,/(?=\()/],className:{1:"keyword",3:"title.function"},contains:[{begin:/\(\)/},M]},Z="(\\([^()]*(\\([^()]*(\\([^()]*\\)[^()]*)*\\)[^()]*)*\\)|"+g.UNDERSCORE_IDENT_RE+")\\s*=>",J={match:[/const|var|let/,/\s+/,d,/\s*/,/=\s*/,/(async\s*)?/,o.lookahead(Z)],keywords:"async",className:{1:"keyword",3:"title.function"},contains:[M]};return{name:"JavaScript",aliases:["js","jsx","mjs","cjs"],keywords:l,exports:{PARAMS_CONTAINS:D,CLASS_REFERENCE:P,TEMPLATE_STRING:N},illegal:/#(?![$_A-Za-z])/,contains:[g.SHEBANG({label:"shebang",binary:"node",relevance:5}),{label:"use_strict",scope:"meta",relevance:10,match:/^[^\S\r\n\u2028\u2029]*[''"]use (strict|asm)[''"]/},g.APOS_STRING_MODE,g.QUOTE_STRING_MODE,w,u,f,N,k,{match:/\$\d+/},_,P,{scope:"attr",match:d+o.lookahead(":"),relevance:0},J,{begin:E,keywords:"return throw case",relevance:0,contains:[k,g.REGEXP_MODE,{className:"function",begin:Z,returnBegin:!0,end:"\\s*=>",contains:[{className:"params",variants:[{begin:g.UNDERSCORE_IDENT_RE,relevance:0},{className:null,begin:/\(\s*\)/,skip:!0},{begin:/(\s*)\(/,end:/\)/,excludeBegin:!0,excludeEnd:!0,keywords:l,contains:D}]}]},{begin:/,/,relevance:0},{match:/\s+/,relevance:0},{variants:[{begin:"<>",end:"</>"},{match:/<[A-Za-z0-9\\._:-]+\s*\/>/},{begin:m.begin,"on:begin":m.isTrulyOpeningTag,end:m.end}],subLanguage:"xml",contains:[{begin:m.begin,end:m.end,skip:!0,contains:["self"]}]}]},q,{beginKeywords:"while if switch catch for"},{begin:"\\b(?!function)"+g.UNDERSCORE_IDENT_RE+"\\([^()]*(\\([^()]*(\\([^()]*\\)[^()]*)*\\)[^()]*)*\\)\\s*\\{",returnBegin:!0,label:"func.def",contains:[M,g.inherit(g.TITLE_MODE,{begin:d,className:"title.function"})]},{match:/\.\.\./,relevance:0},G,{match:"\\$"+d,relevance:0},{match:[/\bconstructor(?=\s*\()/],className:{1:"title.function"},contains:[M]},ae,{relevance:0,match:/\b[A-Z][A-Z_0-9]+\b/,className:"variable.constant"},L,Y,{match:/\$[(.]/}]}}})(),Xe=ut;var bt=(()=>{"use strict";let e="[A-Za-z$_][0-9A-Za-z$_]*",n=["as","in","of","if","for","while","finally","var","new","function","do","return","void","else","break","catch","instanceof","with","throw","case","default","try","switch","continue","typeof","delete","let","yield","const","class","debugger","async","await","static","import","from","export","extends","using"],t=["true","false","null","undefined","NaN","Infinity"],i=["Object","Function","Boolean","Symbol","Math","Date","Number","BigInt","String","RegExp","Array","Float32Array","Float64Array","Int8Array","Uint8Array","Uint8ClampedArray","Int16Array","Int32Array","Uint16Array","Uint32Array","BigInt64Array","BigUint64Array","Set","Map","WeakSet","WeakMap","ArrayBuffer","SharedArrayBuffer","Atomics","DataView","JSON","Promise","Generator","GeneratorFunction","AsyncFunction","Reflect","Proxy","Intl","WebAssembly"],s=["Error","EvalError","InternalError","RangeError","ReferenceError","SyntaxError","TypeError","URIError"],a=["setInterval","setTimeout","clearInterval","clearTimeout","require","exports","eval","isFinite","isNaN","parseFloat","parseInt","decodeURI","decodeURIComponent","encodeURI","encodeURIComponent","escape","unescape"],c=["arguments","this","super","console","window","document","localStorage","sessionStorage","module","self","global"],r=[].concat(a,i,s);function g(o){let d=o.regex,m=e,l={begin:/<[A-Za-z0-9\\._:-]+/,end:/\/[A-Za-z0-9\\._:-]+>|\/>/,isTrulyOpeningTag:(B,O)=>{let X=B[0].length+B.index,$=B.input[X];if($==="<"||$===","||$==="[")return void O.ignoreMatch();let T;$===">"&&(((K,{after:Q})=>{let ee="</"+K[0].slice(1);return K.input.indexOf(ee,Q)!==-1})(B,{after:X})||O.ignoreMatch());let H=B.input.substring(X);((T=H.match(/^\s*=/))||(T=H.match(/^\s+extends\s+/))&&T.index===0)&&O.ignoreMatch()}},p={$pattern:e,keyword:n,literal:t,built_in:r,"variable.language":c},h="[0-9](_?[0-9])*",b=`\\.(${h})`,_="0|[1-9](_?[0-9])*|0[0-7]*[89][0-9]*",v={className:"number",variants:[{begin:`(\\b(${_})((${b})|\\.)?|(${b}))[eE][+-]?(${h})\\b`},{begin:`\\b(${_})\\b((${b})\\b|\\.)?|(${b})\\b`},{begin:"\\b(0|[1-9](_?[0-9])*)n\\b"},{begin:"\\b0[xX][0-9a-fA-F](_?[0-9a-fA-F])*n?\\b"},{begin:"\\b0[bB][0-1](_?[0-1])*n?\\b"},{begin:"\\b0[oO][0-7](_?[0-7])*n?\\b"},{begin:"\\b0[0-7]+n?\\b"}],relevance:0},w={className:"subst",begin:"\\$\\{",end:"\\}",keywords:p,contains:[]},u={begin:".?html`",end:"",starts:{end:"`",returnEnd:!1,contains:[o.BACKSLASH_ESCAPE,w],subLanguage:"xml"}},f={begin:".?css`",end:"",starts:{end:"`",returnEnd:!1,contains:[o.BACKSLASH_ESCAPE,w],subLanguage:"css"}},N={begin:".?gql`",end:"",starts:{end:"`",returnEnd:!1,contains:[o.BACKSLASH_ESCAPE,w],subLanguage:"graphql"}},k={className:"string",begin:"`",end:"`",contains:[o.BACKSLASH_ESCAPE,w]},E={className:"comment",variants:[o.COMMENT(/\/\*\*(?!\/)/,"\\*/",{relevance:0,contains:[{begin:"(?=@[A-Za-z]+)",relevance:0,contains:[{className:"doctag",begin:"@[A-Za-z]+"},{className:"type",begin:"\\{",end:"\\}",excludeEnd:!0,excludeBegin:!0,relevance:0},{className:"variable",begin:m+"(?=\\s*(-)|$)",endsParent:!0,relevance:0},{begin:/(?=[^\n])\s/,relevance:0}]}]}),o.C_BLOCK_COMMENT_MODE,o.C_LINE_COMMENT_MODE]},A="("+o.RE_STARTERS_RE+"|\\b(case|return|throw)\\b)\\s*",C=[o.APOS_STRING_MODE,o.QUOTE_STRING_MODE,u,f,N,k,{match:/\$\d+/},v];w.contains=C.concat({begin:/\{/,end:/\}/,keywords:p,contains:["self",E,{match:/\+\+|--/,skip:!0},{begin:d.concat(A,/(?=\/)/),end:/(?=\S)/,keywords:"return throw case",contains:[E,o.inherit(o.REGEXP_MODE,{endsParent:!0})]}].concat(C)});let D=[].concat(E,w.contains),M=D.concat([{begin:/(\s*)\(/,end:/\)/,keywords:p,contains:["self"].concat(D)}]),L={className:"params",begin:/(\s*)\(/,end:/\)/,excludeBegin:!0,excludeEnd:!0,keywords:p,contains:M},P={variants:[{match:[/class/,/\s+/,m,/\s+/,/extends/,/\s+/,d.concat(m,"(",d.concat(/\./,m),")*")],scope:{1:"keyword",3:"title.class",5:"keyword",7:"title.class.inherited"}},{match:[/class/,/\s+/,m],scope:{1:"keyword",3:"title.class"}}]},q={relevance:0,match:d.either(/\bJSON/,/\b[A-Z][a-z]+([A-Z][a-z]*|\d[a-z]+|\d)*/,/\b[A-Z]{2,}([A-Z][a-z]+|\d)+([A-Z][a-z]*)*/,/\b[A-Z]{2,}[a-z]+([A-Z][a-z]+|\d)*([A-Z][a-z]*)*/),scope:"title.class",keywords:{_:[...i,...s]}},ae={variants:[{match:[/function/,/\s+/,m,/(?=\s*\()/]},{match:[/function/,/\s*(?=\()/]}],className:{1:"keyword",3:"title.function"},label:"func.def",contains:[L],illegal:/%/},W={match:d.concat(/\b/,(G=[...a,"super","import","await"].map(B=>B+"\\s*\\("),d.concat("(?!",G.join("|"),")")),m,d.lookahead(/\s*\(/)),className:"title.function",relevance:0};var G;let Y={begin:d.concat(/\./,d.lookahead(d.concat(m,/(?![0-9A-Za-z$_(])/))),end:m,excludeBegin:!0,keywords:"prototype",className:"property",relevance:0},Z={match:[/get|set/,/\s+/,m,/(?=\()/],className:{1:"keyword",3:"title.function"},contains:[{begin:/\(\)/},L]},J="(\\([^()]*(\\([^()]*(\\([^()]*\\)[^()]*)*\\)[^()]*)*\\)|"+o.UNDERSCORE_IDENT_RE+")\\s*=>",U={match:[/const|var|let/,/\s+/,m,/\s*/,/=\s*/,/(async\s*)?/,d.lookahead(J)],keywords:"async",className:{1:"keyword",3:"title.function"},contains:[L]};return{name:"JavaScript",aliases:["js","jsx","mjs","cjs"],keywords:p,exports:{PARAMS_CONTAINS:M,CLASS_REFERENCE:q,TEMPLATE_STRING:k},illegal:/#(?![$_A-Za-z])/,contains:[o.SHEBANG({label:"shebang",binary:"node",relevance:5}),{label:"use_strict",scope:"meta",relevance:10,match:/^[^\S\r\n\u2028\u2029]*[''"]use (strict|asm)[''"]/},o.APOS_STRING_MODE,o.QUOTE_STRING_MODE,u,f,N,k,E,{match:/\$\d+/},v,q,{scope:"attr",match:m+d.lookahead(":"),relevance:0},U,{begin:A,keywords:"return throw case",relevance:0,contains:[E,o.REGEXP_MODE,{className:"function",begin:J,returnBegin:!0,end:"\\s*=>",contains:[{className:"params",variants:[{begin:o.UNDERSCORE_IDENT_RE,relevance:0},{className:null,begin:/\(\s*\)/,skip:!0},{begin:/(\s*)\(/,end:/\)/,excludeBegin:!0,excludeEnd:!0,keywords:p,contains:M}]}]},{begin:/,/,relevance:0},{match:/\s+/,relevance:0},{variants:[{begin:"<>",end:"</>"},{match:/<[A-Za-z0-9\\._:-]+\s*\/>/},{begin:l.begin,"on:begin":l.isTrulyOpeningTag,end:l.end}],subLanguage:"xml",contains:[{begin:l.begin,end:l.end,skip:!0,contains:["self"]}]}]},ae,{beginKeywords:"while if switch catch for"},{begin:"\\b(?!function)"+o.UNDERSCORE_IDENT_RE+"\\([^()]*(\\([^()]*(\\([^()]*\\)[^()]*)*\\)[^()]*)*\\)\\s*\\{",returnBegin:!0,label:"func.def",contains:[L,o.inherit(o.TITLE_MODE,{begin:m,className:"title.function"})]},{match:/\.\.\./,relevance:0},Y,{match:"\\$"+m,relevance:0},{match:[/\bconstructor(?=\s*\()/],className:{1:"title.function"},contains:[L]},W,{relevance:0,match:/\b[A-Z][A-Z_0-9]+\b/,className:"variable.constant"},P,Z,{match:/\$[(.]/}]}}return o=>{let d=o.regex,m=g(o),l=e,p=["any","void","number","boolean","string","object","never","symbol","bigint","unknown"],h={begin:[/namespace/,/\s+/,o.IDENT_RE],beginScope:{1:"keyword",3:"title.class"}},b={beginKeywords:"interface",end:/\{/,excludeEnd:!0,keywords:{keyword:"interface extends",built_in:p},contains:[m.exports.CLASS_REFERENCE]},_={$pattern:e,keyword:n.concat(["type","interface","public","private","protected","implements","declare","abstract","readonly","enum","override","satisfies"]),literal:t,built_in:r.concat(p),"variable.language":c},v={className:"meta",begin:"@"+l},w=(E,A,C)=>{let D=E.contains.findIndex(M=>M.label===A);if(D===-1)throw Error("can not find mode to replace");E.contains.splice(D,1,C)};Object.assign(m.keywords,_),m.exports.PARAMS_CONTAINS.push(v);let u=m.contains.find(E=>E.scope==="attr"),f=Object.assign({},u,{match:d.concat(l,d.lookahead(/\s*\?:/))});m.exports.PARAMS_CONTAINS.push([m.exports.CLASS_REFERENCE,u,f]),m.contains=m.contains.concat([v,h,b,f]),w(m,"shebang",o.SHEBANG()),w(m,"use_strict",{scope:"meta",relevance:10,match:/^[^\S\r\n\u2028\u2029]*[''"]use strict[''"]/});let N=m.contains.find(E=>E.label==="func.def");N.relevance=0;let k={begin:/</,end:/>/,keywords:_,contains:[{match:/=>/},o.APOS_STRING_MODE,o.QUOTE_STRING_MODE,m.exports.TEMPLATE_STRING,m.exports.CLASS_REFERENCE,"self"]};return N.variants.unshift({match:[/function/,/\s+/,l,/(?=\s*<)/]}),N.contains.unshift(k),Object.assign(m,{name:"TypeScript",aliases:["ts","tsx","mts","cts"]}),m}})(),Qe=bt;var mt=(()=>{"use strict";let e={scope:"number",match:"([-+]?)(\\b0[xX][a-fA-F0-9]+|(\\b\\d+(\\.\\d*)?|\\.\\d+)([eE][-+]?\\d+)?)|NaN|[-+]?Infinity",relevance:0};return n=>{let t=["true","false","null"],i={scope:"literal",beginKeywords:t.join(" ")};return{name:"JSON",aliases:["jsonc","json5"],keywords:{literal:t},contains:[{className:"attr",begin:/(("(\\.|[^\\"\r\n])*")|(''(\\.|[^\\''\r\n])*''))(?=\s*:)/,relevance:1.01},{match:/[{}[\],:]/,className:"punctuation",relevance:0},n.APOS_STRING_MODE,n.QUOTE_STRING_MODE,i,e,n.C_LINE_COMMENT_MODE,n.C_BLOCK_COMMENT_MODE],illegal:"\\S"}}})(),Ve=mt;var pt=(()=>{"use strict";return e=>{let n={begin:/<\/?[A-Za-z_]/,end:">",subLanguage:"xml",relevance:0},t=/(?:(?:data|javascript|mailto):|[A-Za-z][A-Za-z0-9+.-]*:\/\/)/y,i={};function s(l,p){return{data:i,begin:/\[/,relevance:p,"on:begin":(h,b)=>{let{index:_}=h,{data:v}=b;(v.input!==h.input||_<v.line.start||_>=v.line.end)&&(v.line=((u,f)=>{let N={reference:-1,absolute:-1,relative:-1,any:-1},k=Object.assign({},N),E=f;for(;E<u.length&&!/[\n\r\u2028\u2029]/.test(u[E]);E++)if(u[E]==="]"){if(N.reference=k.reference,u[E+1]==="["&&(k.reference=E),u[E+1]!=="(")continue;k.any=E,t.lastIndex=E+2,t.test(u)&&(k.absolute=E),/[./?&#]/.test(u[E+2])&&(k.relative=E)}else u[E]===")"&&(N.any=k.any,N.absolute=k.absolute,N.relative=k.relative);return{start:f,end:E,last:N}})(h.input,_),v.input=h.input);let{last:w}=v.line;w[l]<_+(l==="any"?1:2)&&b.ignoreMatch()}}}let a={match:/\[/,relevance:0},c={variants:[s("reference",0),s("absolute",2),s("relative",1),s("any",0)],returnBegin:!0,contains:[{match:/\[(?=\])/},{className:"string",relevance:0,begin:"\\[",end:"\\]",excludeBegin:!0,returnEnd:!0},{className:"link",relevance:0,begin:"\\]\\(",end:"\\)",excludeBegin:!0,excludeEnd:!0},{className:"symbol",relevance:0,begin:"\\]\\[",end:"\\]",excludeBegin:!0,excludeEnd:!0}]},r={className:"strong",contains:[],variants:[{begin:/_{2}(?!\s)/,end:/_{2}/},{begin:/\*{2}(?!\s)/,end:/\*{2}/}]},g={className:"emphasis",contains:[],variants:[{begin:/\*(?![*\s])/,end:/\*/},{begin:/_(?![_\s])/,end:/_/,relevance:0}]},o=e.inherit(r,{contains:[]}),d=e.inherit(g,{contains:[]});r.contains.push(d),g.contains.push(o);let m=[n,c,a];return[r,g,o,d].forEach(l=>{l.contains=l.contains.concat(m)}),m=m.concat(r,g),{name:"Markdown",aliases:["md","mkdown","mkd"],contains:[{className:"section",variants:[{begin:"^#{1,6}",end:"$",contains:m},{begin:"(?=^.+?\\n[=-]{2,}$)",contains:[{begin:"^[=-]*$"},{begin:"^",end:"\\n",contains:m}]}]},n,{className:"bullet",begin:"^[ 	]*([*+-]|(\\d+\\.))(?=\\s+)",end:"\\s+",excludeEnd:!0},{match:/^ {0,3}([-*_])[ \t]*(?:\1[ \t]*){2,}$/},r,g,{className:"quote",begin:"^>\\s+",contains:m,end:"$"},{className:"code",variants:[{begin:/(`{3,})(?=[^`])/,end:/(`{3,})[ ]*/,"on:begin":(l,p)=>{p.data._beginLen=l[1].length},"on:end":(l,p)=>{l[1].length<p.data._beginLen&&p.ignoreMatch()}},{begin:/(~{3,})(?=[^~])/,end:/(~{3,})[ ]*/,"on:begin":(l,p)=>{p.data._beginLen=l[1].length},"on:end":(l,p)=>{l[1].length<p.data._beginLen&&p.ignoreMatch()}},{begin:"```",end:"```+[ ]*$"},{begin:"~~~",end:"~~~+[ ]*$"},{begin:"`.+?`"},{begin:"(?=^( {4}|\\t))",contains:[{begin:"^( {4}|\\t)",end:"(\\n)$"}],relevance:0}]},c,{begin:/^\[[^\n]+\]:/,returnBegin:!0,contains:[{className:"symbol",begin:/\[/,end:/\]/,excludeBegin:!0,excludeEnd:!0},{className:"link",begin:/:\s*/,end:/$/,excludeBegin:!0}]},a,{scope:"literal",match:/&([a-zA-Z0-9]+|#[0-9]{1,7}|#[Xx][0-9a-fA-F]{1,6});/}]}}})(),Je=pt;var ht=(()=>{"use strict";return e=>{let n=e.regex,t=/(r#)?/,i=n.concat(t,e.UNDERSCORE_IDENT_RE),s=n.concat(t,e.IDENT_RE),a={scope:"title.function.invoke",relevance:0,begin:n.concat(/\b/,/(?!(?:let|for|while|if|else|match)\b)/,s,n.lookahead(/\s*\(/))},c=[e.C_LINE_COMMENT_MODE,e.COMMENT("/\\*","\\*/",{contains:["self"]})],r="([ui](8|16|32|64|128|size)|f(16|32|64|128))?",g=["drop ","Copy","Send","Sized","Sync","Drop","Fn","FnMut","FnOnce","ToOwned","Clone","Debug","PartialEq","PartialOrd","Eq","Ord","AsRef","AsMut","Into","From","Default","Iterator","Extend","IntoIterator","DoubleEndedIterator","ExactSizeIterator","SliceConcatExt","ToString","assert!","assert_eq!","bitflags!","bytes!","cfg!","col!","concat!","concat_idents!","debug_assert!","debug_assert_eq!","env!","eprintln!","panic!","file!","format!","format_args!","include_bytes!","include_str!","line!","local_data_key!","module_path!","option_env!","print!","println!","select!","stringify!","try!","unimplemented!","unreachable!","vec!","write!","writeln!","macro_rules!","assert_ne!","debug_assert_ne!"],o=e.inherit(e.QUOTE_STRING_MODE,{begin:/b?"/,illegal:null}),d=e.END_SAME_AS_BEGIN({scope:"string",begin:/b?r(#{0,255})"/,end:/"(#{0,255})/}),m={scope:"string",begin:/b?''/,end:/''/,contains:[{scope:"char.escape",match:/\\(''|"|\\|\w|x\w{2}|u\w{4}|U\w{8})/}]},l=["i8","i16","i32","i64","i128","isize","u8","u16","u32","u64","u128","usize","f16","f32","f64","f128","str","char","bool","Box","Option","Result","String","Vec"];return{name:"Rust",aliases:["rs"],keywords:{$pattern:e.IDENT_RE+"!?",type:l,keyword:["abstract","as","async","await","become","box","break","const","continue","crate","do","dyn","else","enum","extern","false","final","fn","for","if","impl","in","let","loop","macro","match","mod","move","mut","override","priv","pub","raw","ref","return","self","Self","static","struct","super","trait","true","try","type","typeof","union","unsafe","unsized","use","virtual","where","while","yield"],literal:["true","false","Some","None","Ok","Err"],built_in:g},illegal:"</",contains:[e.C_LINE_COMMENT_MODE,e.COMMENT("/\\*","\\*/",{contains:["self"]}),o,{scope:"symbol",begin:/''[a-zA-Z_][a-zA-Z0-9_]*(?!'')/},d,m,{scope:"number",variants:[{begin:"\\b0b([01_]+)"+r},{begin:"\\b0o([0-7_]+)"+r},{begin:"\\b0x([A-Fa-f0-9_]+)"+r},{begin:"\\b(\\d[\\d_]*(\\.[0-9_]+)?([eE][+-]?[0-9_]+)?)"+r}],relevance:0},{begin:[/\bsafe/,/\s+/,/extern/],scope:{1:"keyword",3:"keyword"}},{begin:[/fn/,/\s+/,i],scope:{1:"keyword",3:"title.function"}},{scope:"meta",begin:"#!?\\[",end:"\\]",contains:[...c,o,d,m,{variants:[{begin:/\(/,end:/\)/},{begin:/\[/,end:/\]/},{begin:/\{/,end:/\}/}],contains:["self",...c,o,d,m]}]},{begin:[/let/,/\s+/,/(?:mut\s+)?/,i],scope:{1:"keyword",3:"keyword",4:"variable"}},{begin:[/for/,/\s+/,i,/\s+/,/in/],scope:{1:"keyword",3:"variable",5:"keyword"}},{begin:[/type/,/\s+/,i],scope:{1:"keyword",3:"title.class"}},{begin:[/(?:trait|enum|struct|union|impl|for)/,/\s+/,i],scope:{1:"keyword",3:"title.class"}},{begin:e.IDENT_RE+"::",keywords:{keyword:"Self",built_in:g,type:l}},{scope:"punctuation",begin:"->"},a]}}})(),Ye=ht;var ft=(()=>{"use strict";return e=>{let n="[a-z][a-zA-Z0-9_]*",t={className:"string",begin:"\\$.{1}"},i={className:"symbol",begin:"#"+e.UNDERSCORE_IDENT_RE};return{name:"Smalltalk",aliases:["st"],keywords:["self","super","nil","true","false","thisContext"],contains:[e.COMMENT(''"'',''"''),e.APOS_STRING_MODE,{className:"type",begin:"\\b[A-Z][A-Za-z0-9_]*",relevance:0},{begin:n+":",relevance:0},e.C_NUMBER_MODE,i,t,{begin:"\\|[ ]*"+n+"([ ]+"+n+")*[ ]*\\|",returnBegin:!0,end:/\|/,illegal:/\S/,contains:[{begin:"(\\|[ ]*)?"+n}]},{begin:"#\\(",end:"\\)",contains:[e.APOS_STRING_MODE,t,e.C_NUMBER_MODE,i]}]}}})(),en=ft;var _t=(()=>{"use strict";return e=>{let n=e.regex,t=/[\p{XID_Start}_]\p{XID_Continue}*/u,i=n.concat(t,"(?:",/[ \t]*\.[ \t]*/,t,")*"),s=n.concat(/[ \t]*/,n.either(n.concat(/(?:\.[ \t]*)*/,i,/[ \t]+/),/(?:\.[ \t]*)+/),/import\b/),a=["and","as","assert","async","await","break","case","class","continue","def","del","elif","else","except","finally","for","from","global","if","import","in","is","lambda","lazy","match","nonlocal|10","not","or","pass","raise","return","try","while","with","yield"],c={$pattern:/[A-Za-z]\w+|__\w+__/,keyword:a,built_in:["__import__","abs","aiter","all","anext","any","ascii","bin","bool","breakpoint","bytearray","bytes","callable","chr","classmethod","compile","complex","delattr","dict","dir","divmod","enumerate","eval","exec","filter","float","format","frozendict","frozenset","getattr","globals","hasattr","hash","help","hex","id","input","int","isinstance","issubclass","iter","len","list","locals","map","max","memoryview","min","next","object","oct","open","ord","pow","print","property","range","repr","reversed","round","sentinel","set","setattr","slice","sorted","staticmethod","str","sum","super","tuple","type","vars","zip"],literal:["__debug__","Ellipsis","False","None","NotImplemented","True"],type:["Any","Callable","Coroutine","Dict","List","Literal","Generic","Optional","Sequence","Set","Tuple","Type","Union"]},r={variants:[{match:[/^[ \t]{0,40}/,/>>> /],scope:{2:"meta"}},{match:/^\.\.\. /,scope:"meta"}]},g={className:"subst",begin:/\{/,end:/\}/,keywords:c,illegal:/#/},o={begin:/:/,end:/(?=\})/,contains:[]},d={begin:/\{/,end:/\}/,keywords:c,contains:[]},m={begin:/\(/,end:/\)/,keywords:c,contains:[]},l={begin:/\[/,end:/\]/,keywords:c,contains:[]},p={begin:/\{\{/,relevance:0},h={begin:/\\[^{]/},b={begin:/\\N\{[^{}\n]*\}/},_={className:"string",contains:[e.BACKSLASH_ESCAPE],variants:[{begin:/([uU]|[bB]|[rR]|[bB][rR]|[rR][bB])?''''''/,end:/''''''/,contains:[e.BACKSLASH_ESCAPE,r],relevance:10},{begin:/([uU]|[bB]|[rR]|[bB][rR]|[rR][bB])?"""/,end:/"""/,contains:[e.BACKSLASH_ESCAPE,r],relevance:10},{begin:/[fFtT]''''''/,end:/''''''/,contains:[b,h,r,p,g]},{begin:/[fFtT]"""/,end:/"""/,contains:[b,h,r,p,g]},{begin:/([fFtT][rR]|[rR][fFtT])''''''/,end:/''''''/,contains:[h,r,p,g]},{begin:/([fFtT][rR]|[rR][fFtT])"""/,end:/"""/,contains:[h,r,p,g]},{begin:/([uU]|[rR])''/,end:/''/,relevance:10},{begin:/([uU]|[rR])"/,end:/"/,relevance:10},{begin:/([bB]|[bB][rR]|[rR][bB])''/,end:/''/},{begin:/([bB]|[bB][rR]|[rR][bB])"/,end:/"/},{begin:/[fFtT]''/,end:/''/,contains:[b,h,p,g]},{begin:/[fFtT]"/,end:/"/,contains:[b,h,p,g]},{begin:/([fFtT][rR]|[rR][fFtT])''/,end:/''/,contains:[h,p,g]},{begin:/([fFtT][rR]|[rR][fFtT])"/,end:/"/,contains:[h,p,g]},e.APOS_STRING_MODE,e.QUOTE_STRING_MODE]},v="[0-9](_?[0-9])*",w=`(\\b(${v}))?\\.(${v})|\\b(${v})\\.`,u="\\b|"+a.join("|"),f={className:"number",relevance:0,variants:[{begin:`(\\b(${v})|(${w}))[eE][+-]?(${v})[jJ]?(?=${u})`},{begin:`(${w})[jJ]?`},{begin:`\\b([1-9](_?[0-9])*|0+(_?0)*)[lLjJ]?(?=${u})`},{begin:`\\b0[bB](_?[01])+[lL]?(?=${u})`},{begin:`\\b0[oO](_?[0-7])+[lL]?(?=${u})`},{begin:`\\b0[xX](_?[0-9a-fA-F])+[lL]?(?=${u})`},{begin:`\\b(${v})[jJ](?=${u})`}]},N={className:"comment",begin:n.lookahead(/# type:/),end:/$/,keywords:c,contains:[{begin:/# type:/},{begin:/#/,end:/\b\B/,endsWithParent:!0}]},k={className:"params",variants:[{className:"",begin:/\(\s*\)/,skip:!0},{begin:/\(/,end:/\)/,excludeBegin:!0,excludeEnd:!0,keywords:c,contains:["self",r,f,_,e.HASH_COMMENT_MODE]}]};return o.contains=[g,f],m.contains=["self",l,d,_,f,r],l.contains=["self",m,d,_,f,r],d.contains=["self",m,l,_,f,r],g.contains=[o,m,l,d,_,f,r],{name:"Python",aliases:["py","gyp","ipython"],unicodeRegex:!0,keywords:c,illegal:/(<\/|\?)|=>/,contains:[r,f,{scope:"variable.language",match:/\bself\b/},{beginKeywords:"if",relevance:0},{match:/\bor\b/,scope:"keyword"},{begin:n.either(/\bimport\b/,n.concat(/\bfrom\b/,n.lookahead(s))),end:/$/,keywords:"from import as",contains:[e.HASH_COMMENT_MODE]},{match:[/\./,t,/(?=\s*\()/],scope:{2:"title.function.invoke"}},{match:[/\./,t,/(?!\s*[\(\[])/],scope:{2:"property"}},_,N,e.HASH_COMMENT_MODE,{match:[/\bdef/,/\s+/,t],scope:{1:"keyword",3:"title.function"},contains:[k]},{variants:[{match:[/\bclass/,/\s+/,t,/\s*/,/\(\s*/,t,/\s*\)/]},{match:[/\bclass/,/\s+/,t]}],scope:{1:"keyword",3:"title.class",6:"title.class.inherited"}},{className:"meta",begin:/^[\t ]*@/,end:/(?=#)|$/,contains:[f,k,_]}]}}})(),nn=_t;var Et=(()=>{"use strict";var e="[0-9](_*[0-9])*",n=`\\.(${e})`,t="[0-9a-fA-F](_*[0-9a-fA-F])*",i={className:"number",variants:[{begin:`(\\b(${e})((${n})|\\.)?|(${n}))[eE][+-]?(${e})[fFdD]?\\b`},{begin:`\\b(${e})((${n})[fFdD]?\\b|\\.([fFdD]\\b)?)`},{begin:`(${n})[fFdD]?\\b`},{begin:`\\b(${e})[fFdD]\\b`},{begin:`\\b0[xX]((${t})\\.?|(${t})?\\.(${t}))[pP][+-]?(${e})[fFdD]?\\b`},{begin:"\\b(0|[1-9](_*[0-9])*)[lL]?\\b"},{begin:`\\b0[xX](${t})[lL]?\\b`},{begin:"\\b0(_*[0-7])*[lL]?\\b"},{begin:"\\b0[bB][01](_*[01])*[lL]?\\b"}],relevance:0};function s(a,c,r){return r===-1?"":a.replace(c,g=>s(a,c,r-1))}return a=>{let c=a.regex,r="[\xC0-\u02B8a-zA-Z_$][\xC0-\u02B8a-zA-Z_$0-9]*",g="(?:(?:\\s*\\[\\s*])+)?",o=r+"(?:\\."+r+")*<@@@>"+g,d="(?:\\?(?:\\s+(?:extends|super)\\s+"+o+")?|"+o+")",m=s("(?:\\s*<\\s*"+d+"(?:\\s*,\\s*"+d+")*\\s*>)?",/<@@@>/g,2),l={keyword:["synchronized","abstract","private","var","static","if","const ","for","while","strictfp","finally","protected","import","native","final","void","enum","else","break","transient","catch","instanceof","volatile","case","assert","package","default","public","try","switch","continue","throws","protected","public","private","module","requires","exports","do","sealed","yield","permits","goto","when"],literal:["false","true","null"],type:["char","boolean","long","float","int","byte","short","double"],built_in:["super","this"]},p={className:"meta",begin:"@"+r,contains:[{begin:/\(/,end:/\)/,contains:["self"]}]},h={className:"params",begin:/\(/,end:/\)/,keywords:l,relevance:0,contains:[a.C_BLOCK_COMMENT_MODE],endsParent:!0};return{name:"Java",aliases:["jsp"],keywords:l,illegal:/<\/|#/,contains:[a.COMMENT("/\\*\\*","\\*/",{relevance:0,contains:[{begin:/\w+@/,relevance:0},{className:"doctag",begin:"@[A-Za-z]+"}]}),{begin:/import java\.[a-z]+\./,keywords:"import",relevance:2},a.C_LINE_COMMENT_MODE,a.C_BLOCK_COMMENT_MODE,{begin:/"""/,end:/"""/,className:"string",contains:[a.BACKSLASH_ESCAPE]},a.APOS_STRING_MODE,a.QUOTE_STRING_MODE,{match:[/\b(?:class|interface|enum|extends|implements|new)/,/\s+/,r],className:{1:"keyword",3:"title.class"}},{match:/non-sealed/,scope:"keyword"},{beginKeywords:"new throw return else yield assert",relevance:0},{begin:[r,c.concat(m,g,/\s+/),r,g,/\s*/,/=(?!=)/],className:{1:"type",3:"variable",6:"operator"}},{begin:[/record/,/\s+/,r],className:{1:"keyword",3:"title.class"},contains:[h,a.C_LINE_COMMENT_MODE,a.C_BLOCK_COMMENT_MODE]},{begin:[r,c.concat(m,g,/\s+/),r,/\s*(?=\()/],className:{1:"type",3:"title.function"},keywords:l,contains:[{className:"params",begin:/\(/,end:/\)/,keywords:l,relevance:0,contains:[p,a.APOS_STRING_MODE,a.QUOTE_STRING_MODE,i,a.C_BLOCK_COMMENT_MODE]},a.C_LINE_COMMENT_MODE,a.C_BLOCK_COMMENT_MODE]},i,p]}}})(),tn=Et;var vt=(()=>{"use strict";return e=>{let n=e.regex,t={keyword:["break","case","chan","const","continue","default","defer","else","fallthrough","for","func","go","goto","if","import","interface","map","package","range","return","select","struct","switch","type","var"],type:["any","bool","byte","comparable","complex64","complex128","error","float32","float64","int8","int16","int32","int64","string","uint8","uint16","uint32","uint64","int","uint","uintptr","rune"],literal:["true","false","iota","nil"],built_in:["append","cap","clear","close","complex","copy","imag","len","make","max","min","new","panic","print","println","real","recover","delete"]},i={scope:"params",begin:/\(/,end:/\)/,endsParent:!0,keywords:t,illegal:/["'']/},s=e.inherit(i,{begin:n.concat(/\(/,n.lookahead(/[^)]+\)\s*(?!func\b)[a-zA-Z_]\w*\s*\(/)),endsParent:!1});return{name:"Go",aliases:["golang"],keywords:t,illegal:"</",contains:[e.C_LINE_COMMENT_MODE,e.C_BLOCK_COMMENT_MODE,{className:"string",variants:[e.QUOTE_STRING_MODE,e.APOS_STRING_MODE,{begin:"`",end:"`"}]},{className:"number",variants:[{match:/-?\b0[xX]\.[a-fA-F0-9](_?[a-fA-F0-9])*[pP][+-]?\d(_?\d)*i?/,relevance:0},{match:/-?\b0[xX](_?[a-fA-F0-9])+((\.([a-fA-F0-9](_?[a-fA-F0-9])*)?)?[pP][+-]?\d(_?\d)*)?i?/,relevance:0},{match:/-?\b0[oO](_?[0-7])*i?/,relevance:0},{match:/-?\b0[bB](_?[01])*i?/,relevance:0},{match:/-?\.\d(_?\d)*([eE][+-]?\d(_?\d)*)?i?/,relevance:0},{match:/-?\b\d(_?\d)*(\.(\d(_?\d)*)?)?([eE][+-]?\d(_?\d)*)?i?/,relevance:0}]},{begin:/:=/},{className:"function",beginKeywords:"func",end:"\\s*(\\{|$)",excludeEnd:!0,contains:[s,e.TITLE_MODE,i]}]}}})(),an=vt;var yt=(()=>{"use strict";return e=>{let n=e.regex,t=e.COMMENT("//","$",{contains:[{begin:/\\\n/}]}),i="decltype\\(auto\\)",s="[a-zA-Z_]\\w*::",a="("+i+"|"+n.optional(s)+"[a-zA-Z_]\\w*"+n.optional("<[^<>]+>")+")",c={className:"type",variants:[{begin:"\\b[a-z\\d_]*_t\\b"},{match:n.concat(/\batomic_/,n.either("bool","char","schar","uchar","short","ushort","int","uint","long","ulong","llong","ullong","char16_t","char32_t","wchar_t","int_least8_t","uint_least8_t","int_least16_t","uint_least16_t","int_least32_t","uint_least32_t","int_least64_t","uint_least64_t","int_fast8_t","uint_fast8_t","int_fast16_t","uint_fast16_t","int_fast32_t","uint_fast32_t","int_fast64_t","uint_fast64_t","intptr_t","uintptr_t","size_t","ptrdiff_t","intmax_t","uintmax_t"),/\b/)}]},r={className:"string",variants:[{begin:''(u8?|U|L)?"'',end:''"'',illegal:"\\n",contains:[e.BACKSLASH_ESCAPE]},{begin:"(u8?|U|L)?''(\\\\(x[0-9A-Fa-f]{2}|u[0-9A-Fa-f]{4,8}|[0-7]{3}|\\S)|.)",end:"''",illegal:"."},e.END_SAME_AS_BEGIN({begin:/(?:u8?|U|L)?R"([^()\\\s"]{0,16})\(/,end:/\)([^()\\\s"]{0,16})"/})]},g={className:"number",variants:[{match:/\b(0b[01'']+)/},{match:/(-?)\b([\d'']+(\.[\d'']*)?|\.[\d'']+)((ll|LL|l|L)(u|U)?|(u|U)(ll|LL|l|L)?|f|F|b|B)/},{match:/(-?)\b(0[xX][a-fA-F0-9]+(?:''[a-fA-F0-9]+)*(?:\.[a-fA-F0-9]*(?:''[a-fA-F0-9]*)*)?(?:[pP][-+]?[0-9]+)?(l|L)?(u|U)?)/},{match:/(-?)\b\d+(?:''\d+)*(?:\.\d*(?:''\d*)*)?(?:[eE][-+]?\d+)?/}],relevance:0},o=[{begin:/\\\n/,relevance:0},e.inherit(r,{className:"string"}),t,e.C_BLOCK_COMMENT_MODE],d={scope:"meta",begin:/#\s*include\b/,end:/$/,keywords:{keyword:"include"},contains:[{begin:/\\\n/},r,{scope:"string",begin:/<.*?>/},t,e.C_BLOCK_COMMENT_MODE]},m={className:"meta",end:/$/,keywords:{keyword:"if else elif endif define undef warning error line pragma _Pragma ifdef ifndef elifdef elifndef include"},variants:[{begin:/#\s*define\b/,contains:[{scope:"number",begin:/[+-]?\b[0-9](?:''?[0-9])*(?:''\\\n[0-9](?:''?[0-9])*)+/},g,...o]},{begin:/#\s*[a-z]+\b/,contains:[{begin:/[+-]?\b[0-9](?:''?[0-9])*(?:''\\\n[0-9](?:''?[0-9])*)*/},...o]}]},l=[d,m],p={className:"title",begin:n.optional(s)+e.IDENT_RE,relevance:0},h=n.optional(s)+e.IDENT_RE+"\\s*\\(",b={keyword:["asm","auto","break","case","continue","default","do","else","enum","extern","for","fortran","goto","if","inline","register","restrict","return","sizeof","typeof","typeof_unqual","struct","switch","typedef","union","volatile","while","_Alignas","_Alignof","_Atomic","_Generic","_Noreturn","_Static_assert","_Thread_local","alignas","alignof","noreturn","static_assert","thread_local","_Pragma"],type:["float","double","signed","unsigned","int","short","long","char","void","_Bool","_BitInt","_Complex","_Imaginary","_Decimal32","_Decimal64","_Decimal96","_Decimal128","_Decimal64x","_Decimal128x","_Float16","_Float32","_Float64","_Float128","_Float32x","_Float64x","_Float128x","const","static","constexpr","complex","bool","imaginary"],literal:["true","false","NULL"],built_in:["stdin","stdout","stderr","abort","abs","acos","asin","atan2","atan","calloc","ceil","cosh","cos","exit","exp","fabs","floor","fmod","fprintf","fputs","free","frexp","fscanf","isalnum","isalpha","iscntrl","isdigit","isgraph","islower","isprint","ispunct","isspace","isupper","isxdigit","tolower","toupper","labs","ldexp","log10","log","malloc","realloc","memchr","memcmp","memcpy","memset","modf","pow","printf","putchar","puts","scanf","sinh","sin","snprintf","sprintf","sqrt","sscanf","strcat","strchr","strcmp","strcpy","strcspn","strlen","strncat","strncmp","strncpy","strpbrk","strrchr","strspn","strstr","tanh","tan","vfprintf","vprintf","vsprintf"]},_=[...l,c,t,e.C_BLOCK_COMMENT_MODE,g,r],v={variants:[{begin:/=/,end:/;/},{begin:/\(/,end:/\)/},{beginKeywords:"new throw return else",end:/;/}],keywords:b,contains:_.concat([{begin:/\(/,end:/\)/,keywords:b,contains:_.concat(["self"]),relevance:0}]),relevance:0},w={begin:"("+a+"[\\*&\\s]+){1,12}"+h,returnBegin:!0,end:/[{;=]/,excludeEnd:!0,keywords:b,illegal:/[^\w\s\*&:<>.]/,contains:[{begin:i,keywords:b,relevance:0},{begin:h,returnBegin:!0,contains:[e.inherit(p,{className:"title.function"})],relevance:0},{relevance:0,match:/,/},{className:"params",begin:/\(/,end:/\)/,keywords:b,relevance:0,contains:[t,e.C_BLOCK_COMMENT_MODE,r,g,c,{begin:/\(/,end:/\)/,keywords:b,relevance:0,contains:["self",t,e.C_BLOCK_COMMENT_MODE,r,g,c]}]},c,t,e.C_BLOCK_COMMENT_MODE,...l]};return{name:"C",aliases:["h"],keywords:b,disableAutodetect:!0,illegal:"</",contains:[].concat(v,w,_,[...l,{begin:e.IDENT_RE+"::",keywords:b},{className:"class",beginKeywords:"enum class struct union",end:/[{;:<>=]/,contains:[{beginKeywords:"final class struct"},e.TITLE_MODE]}]),exports:{preprocessor:m,strings:r,keywords:b}}}})(),rn=yt;var wt=(()=>{"use strict";return e=>{let n=e.regex,t=e.COMMENT("//","$",{contains:[{begin:/\\\n/}]}),i="decltype\\(auto\\)",s="[a-zA-Z_]\\w*::",a="(?!struct)("+i+"|"+n.optional(s)+"[a-zA-Z_]\\w*"+n.optional("<[^<>]+>")+")",c={className:"type",begin:"\\b[a-z\\d_]*_t\\b"},r={className:"string",variants:[{begin:''(u8?|U|L)?"'',end:''"'',illegal:"\\n",contains:[e.BACKSLASH_ESCAPE]},{begin:"(u8?|U|L)?''(\\\\(x[0-9A-Fa-f]{2}|u[0-9A-Fa-f]{4,8}|[0-7]{3}|\\S)|.)",end:"''",illegal:"."},e.END_SAME_AS_BEGIN({begin:/(?:u8?|U|L)?R"([^()\\\s"]{0,16})\(/,end:/\)([^()\\\s"]{0,16})"/})]},g={className:"number",variants:[{begin:"[+-]?(?:(?:\\b[0-9](?:''?[0-9])*\\.(?:[0-9](?:''?[0-9])*)?|\\.[0-9](?:''?[0-9])*)(?:[Ee][+-]?[0-9](?:''?[0-9])*)?|\\b[0-9](?:''?[0-9])*[Ee][+-]?[0-9](?:''?[0-9])*|\\b0[Xx](?:[0-9A-Fa-f](?:''?[0-9A-Fa-f])*(?:\\.(?:[0-9A-Fa-f](?:''?[0-9A-Fa-f])*)?)?|\\.[0-9A-Fa-f](?:''?[0-9A-Fa-f])*)[Pp][+-]?[0-9](?:''?[0-9])*)(?:[Ff](?:16|32|64|128)?|(BF|bf)16|[Ll]|)"},{begin:"[+-]?\\b(?:0[Bb][01](?:''?[01])*|0[Xx][0-9A-Fa-f](?:''?[0-9A-Fa-f])*|0(?:''?[0-7])*|[1-9](?:''?[0-9])*)(?:[Uu](?:LL?|ll?)|[Uu][Zz]?|(?:LL?|ll?)[Uu]?|[Zz][Uu]|)"}],relevance:0},o={scope:"meta",begin:/#\s*include\b/,end:/$/,keywords:["include"],contains:[{begin:/\\\n/},r,{scope:"string",begin:/<.*?>/},t,e.C_BLOCK_COMMENT_MODE]},d=[{begin:/\\\n/,relevance:0},e.inherit(r,{className:"string"}),t,e.C_BLOCK_COMMENT_MODE],m=[o,{className:"meta",end:/$/,keywords:["if","else","elif","embed","endif","define","undef","warning","error","line","pragma","_Pragma","ifdef","ifndef","elifdef","elifndef","include"],variants:[{begin:/#\s*define\b/,contains:[{scope:"number",begin:/[+-]?\b[0-9](?:''?[0-9])*(?:''\\\n[0-9](?:''?[0-9])*)+/},g,...d]},{begin:/#\s*[a-z]+\b/,contains:[{begin:/[+-]?\b[0-9](?:''?[0-9])*(?:''\\\n[0-9](?:''?[0-9])*)*/},...d]}]}],l={className:"title",begin:n.optional(s)+e.IDENT_RE,relevance:0},p=["alignas","alignof","and","and_eq","asm","atomic_cancel","atomic_commit","atomic_noexcept","auto","bitand","bitor","break","case","catch","class","co_await","co_return","co_yield","compl","concept","const_cast|10","consteval","constexpr","constinit","continue","contract_assert","decltype","default","delete","do","dynamic_cast|10","else","enum","explicit","export","extern","false","final","for","friend","goto","if","import","inline","module","mutable","namespace","new","noexcept","not","not_eq","nullptr","operator","or","or_eq","override","pre","private","protected","post","public","reflexpr","register","reinterpret_cast|10","requires","return","sizeof","static_assert","static_cast|10","struct","switch","synchronized","template","this","thread_local","throw","transaction_safe","transaction_safe_dynamic","true","try","typedef","typeid","typename","union","using","virtual","volatile","while","xor","xor_eq","_Atomic","_BitInt"],h=n.optional(s)+`\\b(?!(?:${p.map(N=>N.replace(/\|\d+/,"")).join("|")})\\b)`+e.IDENT_RE+"\\s*\\(",b={type:["bool","char","char16_t","char32_t","char8_t","double","float","int","long","short","void","wchar_t","unsigned","signed","const","static"],keyword:p,literal:["NULL","false","nullopt","nullptr","true"],built_in:["_Pragma"],_type_hints:["any","auto_ptr","barrier","binary_semaphore","bitset","complex","condition_variable","condition_variable_any","counting_semaphore","deque","false_type","flat_map","flat_set","future","imaginary","initializer_list","istringstream","jthread","latch","lock_guard","multimap","multiset","mutex","optional","ostringstream","packaged_task","pair","promise","priority_queue","queue","recursive_mutex","recursive_timed_mutex","scoped_lock","set","shared_future","shared_lock","shared_mutex","shared_timed_mutex","shared_ptr","stack","string_view","stringstream","timed_mutex","thread","true_type","tuple","unique_lock","unique_ptr","unordered_map","unordered_multimap","unordered_multiset","unordered_set","variant","vector","weak_ptr","wstring","wstring_view"]},_=n.either(...p.map(N=>N.replace(/\|\d+$/,""))),v={scope:"function.dispatch",keywords:{_hint:["abort","abs","acos","apply","as_const","asin","atan","atan2","calloc","ceil","cerr","cin","clog","cos","cosh","cout","declval","endl","exchange","exit","exp","fabs","floor","fmod","forward","fprintf","fputs","free","frexp","fscanf","future","invoke","isalnum","isalpha","iscntrl","isdigit","isgraph","islower","isprint","ispunct","isspace","isupper","isxdigit","labs","launder","ldexp","log","log10","make_pair","make_shared","make_shared_for_overwrite","make_tuple","make_unique","malloc","memchr","memcmp","memcpy","memset","modf","move","pow","printf","putchar","puts","realloc","scanf","sin","sinh","snprintf","sprintf","sqrt","sscanf","std","stderr","stdin","stdout","strcat","strchr","strcmp","strcpy","strcspn","strlen","strncat","strncmp","strncpy","strpbrk","strrchr","strspn","strstr","swap","tan","tanh","terminate","to_underlying","tolower","toupper","vfprintf","visit","vprintf","vsprintf"]},begin:n.concat(/\b/,`(?!${_}\\b)`,e.IDENT_RE,n.lookahead(/(<[^<>]+>|)\s*\(/))},w=[v,...m,c,t,e.C_BLOCK_COMMENT_MODE,g,r],u={variants:[{begin:/=/,end:/;/},{begin:/\(/,end:/\)/},{beginKeywords:"new throw return else",end:/;/}],keywords:b,contains:w.concat([{begin:/\(/,end:/\)/,keywords:b,contains:w.concat(["self"]),relevance:0}]),relevance:0},f={className:"function",begin:"("+a+"[\\*&\\s]+){1,12}"+h,returnBegin:!0,end:/[{;=]/,excludeEnd:!0,keywords:b,illegal:/[^\w\s\*&:<>.]/,contains:[{begin:i,keywords:b,relevance:0},{begin:h,returnBegin:!0,contains:[l],relevance:0},{begin:/::/,relevance:0},{begin:/:/,endsWithParent:!0,contains:[r,g]},{relevance:0,match:/,/},{className:"params",begin:/\(/,end:/\)/,keywords:b,relevance:0,contains:[t,e.C_BLOCK_COMMENT_MODE,r,g,c,{begin:/\(/,end:/\)/,keywords:b,relevance:0,contains:["self",t,e.C_BLOCK_COMMENT_MODE,r,g,c]}]},c,t,e.C_BLOCK_COMMENT_MODE,...m]};return{name:"C++",aliases:["cc","c++","h++","hpp","hh","hxx","cxx"],keywords:b,illegal:"</",classNameAliases:{"function.dispatch":"built_in"},contains:[].concat(u,f,v,w,[...m,{begin:"\\b(deque|list|queue|priority_queue|pair|stack|vector|map|set|bitset|multiset|multimap|unordered_map|unordered_set|unordered_multiset|unordered_multimap|array|tuple|optional|variant|function|flat_map|flat_set)\\s*<(?!<)",end:">",keywords:b,contains:["self",c]},{begin:e.IDENT_RE+"::",keywords:b},{match:[/\b(?:enum(?:\s+(?:class|struct))?|class|struct|union)/,/\s+/,/\w+/],className:{1:"keyword",3:"title.class"}}])}}})(),sn=wt;var Nt=(()=>{"use strict";return e=>{let n={keyword:["abstract","as","base","break","case","catch","class","const","continue","do","else","event","explicit","extern","finally","fixed","for","foreach","goto","if","implicit","in","interface","internal","is","lock","namespace","new","operator","out","override","params","private","protected","public","readonly","record","ref","return","scoped","sealed","sizeof","stackalloc","static","struct","switch","this","throw","try","typeof","unchecked","unsafe","using","virtual","void","volatile","while"].concat(["add","alias","and","ascending","args","async","await","by","descending","dynamic","equals","file","from","get","global","group","init","into","join","let","nameof","not","notnull","on","or","orderby","partial","record","remove","required","scoped","select","set","unmanaged","value|0","var","when","where","with","yield"]),built_in:["bool","byte","char","decimal","delegate","double","dynamic","enum","float","int","long","nint","nuint","object","sbyte","short","string","ulong","uint","ushort"],literal:["default","false","null","true"]},t=e.inherit(e.TITLE_MODE,{begin:"[a-zA-Z](\\.?\\w)*"}),i="\\d(_*\\d)*",s="([uU][lL]?|[lL][uU]?)?",a={className:"number",variants:[{begin:"\\b0[bB]_*[01](_*[01])*"+s},{begin:"(-?)\\b0[xX]_*[a-fA-F0-9](_*[a-fA-F0-9])*"+s},{begin:"(-?)(\\b"+i+"(\\.("+i+")?)?|\\."+i+")([eE][-+]?"+i+")?([fFdDmM]|[uU][lL]?|[lL][uU]?)?"}],relevance:0},c={className:"string",begin:''@"'',end:''"'',contains:[{begin:''""''}]},r=e.inherit(c,{illegal:/\n/}),g={className:"subst",begin:/\{/,end:/\}/,keywords:n},o=e.inherit(g,{illegal:/\n/}),d={className:"string",begin:/\$"/,end:''"'',illegal:/\n/,contains:[{begin:/\{\{/},{begin:/\}\}/},e.BACKSLASH_ESCAPE,o]},m={className:"string",begin:/\$@"/,end:''"'',contains:[{begin:/\{\{/},{begin:/\}\}/},{begin:''""''},g]},l=e.inherit(m,{illegal:/\n/,contains:[{begin:/\{\{/},{begin:/\}\}/},{begin:''""''},o]});g.contains=[m,d,c,e.APOS_STRING_MODE,e.QUOTE_STRING_MODE,a,e.C_BLOCK_COMMENT_MODE],o.contains=[l,d,r,e.APOS_STRING_MODE,e.QUOTE_STRING_MODE,a,e.inherit(e.C_BLOCK_COMMENT_MODE,{illegal:/\n/})];let p={variants:[{scope:"string",begin:/"""("*)(?!")(?:(?!"""\1(?!"))[^])*?"""\1(?!")/},m,d,c,e.APOS_STRING_MODE,e.QUOTE_STRING_MODE]},h={begin:"<",end:">",contains:[{beginKeywords:"in out"},t]},b=e.IDENT_RE+"(<"+e.IDENT_RE+"(\\s*,\\s*"+e.IDENT_RE+")*>)?(\\[\\])?",_={begin:"@"+e.IDENT_RE,relevance:0};return{name:"C#",aliases:["cs","c#"],keywords:n,illegal:/::/,contains:[e.COMMENT("///","$",{returnBegin:!0,contains:[{className:"doctag",variants:[{begin:"///",relevance:0},{begin:"<!--|-->"},{begin:"</?",end:">"}]}]}),e.C_LINE_COMMENT_MODE,e.C_BLOCK_COMMENT_MODE,{className:"meta",begin:"#",end:"$",keywords:{keyword:"if else elif endif define undef warning error line region endregion pragma checksum"}},p,a,{beginKeywords:"class interface",relevance:0,end:/[{;=]/,illegal:/[^\s:,]/,contains:[{beginKeywords:"where class"},t,h,e.C_LINE_COMMENT_MODE,e.C_BLOCK_COMMENT_MODE]},{beginKeywords:"namespace",relevance:0,end:/[{;=]/,illegal:/[^\s:]/,contains:[t,e.C_LINE_COMMENT_MODE,e.C_BLOCK_COMMENT_MODE]},{beginKeywords:"record",relevance:0,end:/[{;=]/,illegal:/[^\s:]/,contains:[t,h,e.C_LINE_COMMENT_MODE,e.C_BLOCK_COMMENT_MODE]},{scope:"meta",begin:/^[^\S\r\n\u2028\u2029]*\[(?=\w)/,excludeBegin:!0,end:/\]/,excludeEnd:!0,contains:[{className:"string",begin:/"/,end:/"/}]},{beginKeywords:"new return throw await else",relevance:0},{scope:"function",begin:"\\b("+b+"\\s+){1,10}"+e.IDENT_RE+"\\s*(<[^<>=]+>\\s*)?\\(",returnBegin:!0,end:/\s*[{;=]/,excludeEnd:!0,keywords:n,contains:[{beginKeywords:"public private protected static internal protected abstract async extern override unsafe virtual new sealed partial",relevance:0},{begin:e.IDENT_RE+"\\s*(<[^<>=]+>\\s*)?\\(",returnBegin:!0,contains:[e.TITLE_MODE,h],relevance:0},{match:/\(\)/},{className:"params",begin:/\(/,end:/\)/,excludeBegin:!0,excludeEnd:!0,keywords:n,relevance:0,contains:[p,a,e.C_BLOCK_COMMENT_MODE]},e.C_LINE_COMMENT_MODE,e.C_BLOCK_COMMENT_MODE]},_]}}})(),on=Nt;var xt=(()=>{"use strict";return e=>{let n=e.regex,t={},i={begin:/\$\{/,end:/\}/,contains:["self",{begin:/:-/,contains:[t]}]};Object.assign(t,{className:"variable",variants:[{begin:n.concat(/\$[\w\d#@][\w\d_]*/,"(?![\\w\\d])(?![$])")},i]});let s={className:"subst",begin:/\$\(/,end:/\)/,contains:[e.BACKSLASH_ESCAPE]},a=e.inherit(e.COMMENT(/#/,/$/),{"on:begin":(m,l)=>{if(m.index===0)return;let p=m.input[m.index-1];/\s/.test(p)||l.ignoreMatch()}}),c={begin:/<<-?\s*(?=\w+)/,starts:{contains:[e.END_SAME_AS_BEGIN({begin:/(\w+)/,end:/(\w+)/,className:"string"})]}},r={className:"string",begin:/"/,end:/"/,contains:[e.BACKSLASH_ESCAPE,t,s]};s.contains.push(r);let g={begin:/\$?\(\(/,end:/\)\)/,contains:[{begin:/\d+#[0-9a-f]+/,className:"number"},e.NUMBER_MODE,t]},o=e.SHEBANG({binary:"(fish|bash|zsh|sh|csh|ksh|tcsh|dash|scsh)",relevance:10}),d={scope:"function",begin:/\b\w+\s*\(\s*\)\s*\{/,returnBegin:!0,contains:[e.inherit(e.TITLE_MODE,{begin:/\w+/})],relevance:0};return{name:"Bash",aliases:["sh","zsh"],keywords:{$pattern:/\b[a-z][a-z0-9._-]+\b/,keyword:["if","then","else","elif","fi","time","for","while","until","in","do","done","case","esac","coproc","function","select"],literal:["true","false"],built_in:["break","cd","continue","eval","exec","exit","export","getopts","hash","pwd","readonly","return","shift","test","times","trap","umask","unset","alias","bind","builtin","caller","command","declare","echo","enable","help","let","local","logout","mapfile","printf","read","readarray","source","sudo","type","typeset","ulimit","unalias","set","shopt","autoload","bg","bindkey","bye","cap","chdir","clone","comparguments","compcall","compctl","compdescribe","compfiles","compgroups","compquote","comptags","comptry","compvalues","dirs","disable","disown","echotc","echoti","emulate","fc","fg","float","functions","getcap","getln","history","integer","jobs","kill","limit","log","noglob","popd","print","pushd","pushln","rehash","sched","setcap","setopt","stat","suspend","ttyctl","unfunction","unhash","unlimit","unsetopt","vared","wait","whence","where","which","zcompile","zformat","zftp","zle","zmodload","zparseopts","zprof","zpty","zregexparse","zsocket","zstyle","ztcp","chcon","chgrp","chown","chmod","cp","dd","df","dir","dircolors","ln","ls","mkdir","mkfifo","mknod","mktemp","mv","realpath","rm","rmdir","shred","sync","touch","truncate","vdir","b2sum","base32","base64","cat","cksum","comm","csplit","cut","expand","fmt","fold","head","join","md5sum","nl","numfmt","od","paste","ptx","pr","sha1sum","sha224sum","sha256sum","sha384sum","sha512sum","shuf","sort","split","sum","tac","tail","tr","tsort","unexpand","uniq","wc","arch","basename","chroot","date","dirname","du","echo","env","expr","factor","groups","hostid","id","link","logname","nice","nohup","nproc","pathchk","pinky","printenv","printf","pwd","readlink","runcon","seq","sleep","stat","stdbuf","stty","tee","test","timeout","tty","uname","unlink","uptime","users","who","whoami","yes"]},contains:[o,e.SHEBANG(),d,g,a,{match:[/\s/,/-{1,2}[\w-]+/],scope:{2:"attr"}},c,{match:/(\/[a-z._-]+)+/},r,{match:/\\"/},{className:"string",begin:/''/,end:/''/},{match:/\\''/},t]}}})(),cn=xt;var kt=(()=>{"use strict";return e=>{let n={$pattern:/-?[A-z\.\-]+\b/,keyword:"if else foreach return do while until elseif begin for trap data dynamicparam end break throw param continue finally in switch exit filter try process catch hidden static parameter",built_in:"ac asnp cat cd CFS chdir clc clear clhy cli clp cls clv cnsn compare copy cp cpi cpp curl cvpa dbp del diff dir dnsn ebp echo|0 epal epcsv epsn erase etsn exsn fc fhx fl ft fw gal gbp gc gcb gci gcm gcs gdr gerr ghy gi gin gjb gl gm gmo gp gps gpv group gsn gsnp gsv gtz gu gv gwmi h history icm iex ihy ii ipal ipcsv ipmo ipsn irm ise iwmi iwr kill lp ls man md measure mi mount move mp mv nal ndr ni nmo npssc nsn nv ogv oh popd ps pushd pwd r rbp rcjb rcsn rd rdr ren ri rjb rm rmdir rmo rni rnp rp rsn rsnp rujb rv rvpa rwmi sajb sal saps sasv sbp sc scb select set shcm si sl sleep sls sort sp spjb spps spsv start stz sujb sv swmi tee trcm type wget where wjb write"},t={begin:"`[\\s\\S]",relevance:0},i={className:"variable",variants:[{begin:/\$\B/},{className:"keyword",begin:/\$this/},{begin:/\$[\w\d][\w\d_:]*/}]},s={className:"string",variants:[{begin:/"/,end:/"/},{begin:/@"/,end:/^"@/}],contains:[t,i,{className:"variable",begin:/\$[A-z]/,end:/[^A-z]/}]},a={className:"string",variants:[{begin:/''/,end:/''/},{begin:/@''/,end:/^''@/}]},c=e.inherit(e.COMMENT(null,null),{variants:[{begin:/#/,end:/$/},{begin:/<#/,end:/#>/}],contains:[{className:"doctag",variants:[{begin:/\.(synopsis|description|example|inputs|outputs|notes|link|component|role|functionality)/},{begin:/\.(parameter|forwardhelptargetname|forwardhelpcategory|remotehelprunspace|externalhelp)\s+\S+/}]}]}),r={className:"class",beginKeywords:"class enum",end:/\s*[{]/,excludeEnd:!0,relevance:0,contains:[e.TITLE_MODE]},g={className:"function",begin:/function\s+/,end:/\s*\{|$/,excludeEnd:!0,returnBegin:!0,relevance:0,contains:[{begin:"function",relevance:0,className:"keyword"},{className:"title",begin:/\w[\w\d]*((-)[\w\d]+)*/,relevance:0},{begin:/\(/,end:/\)/,className:"params",relevance:0,contains:[i]}]},o={begin:/using\s/,end:/$/,returnBegin:!0,contains:[s,a,{className:"keyword",begin:/(using|assembly|command|module|namespace|type)/}]},d=/[\w., \t+]/,m=e.regex.concat(/\[/,e.regex.anyNumberOfTimes(d),/\]/),l=e.regex.concat(/\[/,e.regex.anyNumberOfTimes(e.regex.either(d,m)),/\]/),p=e.regex.concat(/\[/,e.regex.anyNumberOfTimes(e.regex.either(d,l)),/\]/),h={scope:"function",begin:e.regex.concat(p,/\s*\w+ ?\(/),end:/$/,returnBegin:!0,contains:[{className:"keyword",begin:"(".concat(n.keyword.toString().replace(/\s/g,"|"),")\\b"),endsParent:!0,relevance:0},e.inherit(e.TITLE_MODE,{endsParent:!0})]},b=[h,c,t,e.NUMBER_MODE,s,a,{className:"built_in",variants:[{begin:"(Add|Clear|Close|Copy|Enter|Exit|Find|Format|Get|Hide|Join|Lock|Move|New|Open|Optimize|Pop|Push|Redo|Remove|Rename|Reset|Resize|Search|Select|Set|Show|Skip|Split|Step|Switch|Undo|Unlock|Watch|Backup|Checkpoint|Compare|Compress|Convert|ConvertFrom|ConvertTo|Dismount|Edit|Expand|Export|Group|Import|Initialize|Limit|Merge|Mount|Out|Publish|Restore|Save|Sync|Unpublish|Update|Approve|Assert|Build|Complete|Confirm|Deny|Deploy|Disable|Enable|Install|Invoke|Register|Request|Restart|Resume|Start|Stop|Submit|Suspend|Uninstall|Unregister|Wait|Debug|Measure|Ping|Repair|Resolve|Test|Trace|Connect|Disconnect|Read|Receive|Send|Write|Block|Grant|Protect|Revoke|Unblock|Unprotect|Use|ForEach|Sort|Tee|Where)+(-)[\\w\\d]+"}]},i,{className:"literal",begin:/\$(null|true|false)\b/},{className:"selector-tag",begin:/@\B/,relevance:0}],_={begin:/\[/,end:/\]/,excludeBegin:!0,excludeEnd:!0,relevance:0,contains:[].concat("self",b,{begin:"(string|char|byte|int|long|bool|decimal|single|double|DateTime|xml|array|hashtable|void)",className:"built_in",relevance:0},{className:"type",begin:/[\.\w\d]+/,relevance:0})};return h.contains.unshift(_),{name:"PowerShell",aliases:["pwsh","ps","ps1"],case_insensitive:!0,keywords:n,contains:b.concat(r,g,o,{variants:[{className:"operator",begin:"(-and|-as|-band|-bnot|-bor|-bxor|-casesensitive|-ccontains|-ceq|-cge|-cgt|-cle|-clike|-clt|-cmatch|-cne|-cnotcontains|-cnotlike|-cnotmatch|-contains|-creplace|-csplit|-eq|-exact|-f|-file|-ge|-gt|-icontains|-ieq|-ige|-igt|-ile|-ilike|-ilt|-imatch|-in|-ine|-inotcontains|-inotlike|-inotmatch|-ireplace|-is|-isnot|-isplit|-join|-le|-like|-lt|-match|-ne|-not|-notcontains|-notin|-notlike|-notmatch|-or|-regex|-replace|-shl|-shr|-split|-wildcard|-xor)\\b"},{className:"literal",begin:/(-){1,2}[\w\d-]+/,relevance:0}]},_)}}})(),ln=kt;var Ot=(()=>{"use strict";return e=>{let n=e.regex,t=e.COMMENT("--","$"),i=["abs","acos","array_agg","asin","atan","avg","cast","ceil","ceiling","coalesce","corr","cos","cosh","count","covar_pop","covar_samp","cume_dist","dense_rank","deref","element","exp","extract","first_value","floor","json_array","json_arrayagg","json_exists","json_object","json_objectagg","json_query","json_table","json_table_primitive","json_value","lag","last_value","lead","listagg","ln","log","log10","lower","max","min","mod","nth_value","ntile","nullif","percent_rank","percentile_cont","percentile_disc","position","position_regex","power","rank","regr_avgx","regr_avgy","regr_count","regr_intercept","regr_r2","regr_slope","regr_sxx","regr_sxy","regr_syy","row_number","sin","sinh","sqrt","stddev_pop","stddev_samp","substring","substring_regex","sum","tan","tanh","translate","translate_regex","treat","trim","trim_array","unnest","upper","value_of","var_pop","var_samp","width_bucket"],s=i,a=["abs","acos","all","allocate","alter","and","any","are","array","array_agg","array_max_cardinality","as","asensitive","asin","asymmetric","at","atan","atomic","authorization","avg","begin","begin_frame","begin_partition","between","bigint","binary","blob","boolean","both","by","call","called","cardinality","cascaded","case","cast","ceil","ceiling","char","char_length","character","character_length","check","classifier","clob","close","coalesce","collate","collect","column","commit","condition","connect","constraint","contains","convert","copy","corr","corresponding","cos","cosh","count","covar_pop","covar_samp","create","cross","cube","cume_dist","current","current_catalog","current_date","current_default_transform_group","current_path","current_role","current_row","current_schema","current_time","current_timestamp","current_path","current_role","current_transform_group_for_type","current_user","cursor","cycle","date","day","deallocate","dec","decimal","decfloat","declare","default","define","delete","dense_rank","deref","describe","deterministic","disconnect","distinct","double","drop","dynamic","each","element","else","empty","end","end_frame","end_partition","end-exec","equals","escape","every","except","exec","execute","exists","exp","external","extract","false","fetch","filter","first_value","float","floor","for","foreign","frame_row","free","from","full","function","fusion","get","global","grant","group","grouping","groups","having","hold","hour","identity","in","indicator","initial","inner","inout","insensitive","insert","int","integer","intersect","intersection","interval","into","is","join","json_array","json_arrayagg","json_exists","json_object","json_objectagg","json_query","json_table","json_table_primitive","json_value","lag","language","large","last_value","lateral","lead","leading","left","like","like_regex","listagg","ln","local","localtime","localtimestamp","log","log10","lower","match","match_number","match_recognize","matches","max","member","merge","method","min","minute","mod","modifies","module","month","multiset","national","natural","nchar","nclob","new","no","none","normalize","not","nth_value","ntile","null","nullif","numeric","octet_length","occurrences_regex","of","offset","old","omit","on","one","only","open","or","order","out","outer","over","overlaps","overlay","parameter","partition","pattern","per","percent","percent_rank","percentile_cont","percentile_disc","period","portion","position","position_regex","power","precedes","precision","prepare","primary","procedure","ptf","range","rank","reads","real","recursive","ref","references","referencing","regr_avgx","regr_avgy","regr_count","regr_intercept","regr_r2","regr_slope","regr_sxx","regr_sxy","regr_syy","release","result","return","returns","revoke","right","rollback","rollup","row","row_number","rows","running","savepoint","scope","scroll","search","second","seek","select","sensitive","session_user","set","show","similar","sin","sinh","skip","smallint","some","specific","specifictype","sql","sqlexception","sqlstate","sqlwarning","sqrt","start","static","stddev_pop","stddev_samp","submultiset","subset","substring","substring_regex","succeeds","sum","symmetric","system","system_time","system_user","table","tablesample","tan","tanh","then","time","timestamp","timezone_hour","timezone_minute","to","trailing","translate","translate_regex","translation","treat","trigger","trim","trim_array","true","truncate","uescape","union","unique","unknown","unnest","update","upper","user","using","value","values","value_of","var_pop","var_samp","varbinary","varchar","varying","versioning","when","whenever","where","width_bucket","window","with","within","without","year","add","asc","collation","desc","final","first","last","view"].filter(o=>!i.includes(o)),c={match:n.concat(/\b/,n.either(...s),/\s*\(/),relevance:0,keywords:{built_in:s}};function r(o){return n.concat(/\b/,n.either(...o.map(d=>d.replace(/\s+/,"\\s+"))),/\b/)}let g={scope:"keyword",match:r(["create table","insert into","primary key","foreign key","not null","alter table","add constraint","grouping sets","on overflow","character set","respect nulls","ignore nulls","nulls first","nulls last","depth first","breadth first"]),relevance:0};return{name:"SQL",case_insensitive:!0,illegal:/[{}]|<\//,keywords:{$pattern:/\b[\w\.]+/,keyword:((o,{exceptions:d,when:m}={})=>{let l=m;return d=d||[],o.map(p=>p.match(/\|\d+$/)||d.includes(p)?p:l(p)?p+"|0":p)})(a,{when:o=>o.length<3}),literal:["true","false","unknown"],type:["bigint","binary","blob","boolean","char","character","clob","date","dec","decfloat","decimal","float","int","integer","interval","nchar","nclob","national","numeric","real","row","smallint","time","timestamp","varchar","varying","varbinary"],built_in:["current_catalog","current_date","current_default_transform_group","current_path","current_role","current_schema","current_transform_group_for_type","current_user","session_user","system_time","system_user","current_time","localtime","current_timestamp","localtimestamp"]},contains:[{scope:"type",match:r(["double precision","large object","with timezone","without timezone"])},g,c,{scope:"variable",match:/@[a-z0-9][a-z0-9_]*/},{scope:"string",variants:[{begin:/''/,end:/''/,contains:[{match:/''''/}]}]},{begin:/"/,end:/"/,contains:[{match:/""/}]},e.C_NUMBER_MODE,e.C_BLOCK_COMMENT_MODE,t,{scope:"operator",match:/[-+*/=%^~]|&&?|\|\|?|!=?|<(?:=>?|<|>)?|>[>=]?/,relevance:0}]}}})(),dn=Ot;var Mt=(()=>{"use strict";return e=>{let n=e.regex,t="true false yes no null",i="[\\w#;/?:@&=+$,.~*''()[\\]]+",s=/\w[^\s,[\]{}]*/,a=/(?:^[ \t]*|[-?:][ \t]+|[[{,][ \t]*|(?:^|\s)!\S*[ \t]+)$/,c=(_,v)=>{let w=_.input.slice(Math.max(0,_.index-128),_.index),u=w.lastIndexOf(`
`)+1,f=w.slice(u);a.test(f)||v.ignoreMatch()},r=new Map,g={scope:"attr",variants:[{begin:/[\w*@][\w*@ :()\./-]{0,1023}:(?=[ \t]|$)/,"on:begin":(_,v)=>{let w=1025-(_[0].length-1);if(_.index<w)return;let u=r.get(w);u||(u=RegExp("^[\\w*@ :()\\./-]{"+w+"}$"),r.set(w,u)),u.test(_.input.slice(_.index-w,_.index))&&v.ignoreMatch()}},{begin:/"[\w*@][\w*@ :()\./-]*":(?=[ \t]|$)/},{begin:/''[\w*@][\w*@ :()\./-]*'':(?=[ \t]|$)/}]},o={className:"string",relevance:0,variants:[{begin:/"/,end:/"/},{begin:/\S+/}],contains:[e.BACKSLASH_ESCAPE,{className:"template-variable",variants:[{begin:/\{\{/,end:/\}\}/},{begin:/%\{/,end:/\}/}]}]},d=e.inherit(o,{variants:[{begin:/''/,end:/''/,contains:[{begin:/''''/,relevance:0}]},{begin:/"/,end:/"/},{begin:/[^\s,{}[\]]+/}]}),m={end:",",endsWithParent:!0,excludeEnd:!0,keywords:t,relevance:0},l={begin:/\{/,end:/\}/,contains:[m],illegal:"\\n",relevance:0},p={begin:"\\[",end:"\\]",contains:[m],illegal:"\\n",relevance:0},h=[g,{className:"meta",begin:"^---\\s*$",relevance:10},{scope:"string",begin:n.concat(/[\|>]/,/([1-9]?[+-])?/,/(?:[ ]*\n)+/,/( +)/,/[^ ][^\n]*\n/,n.anyNumberOfTimes(n.concat(n.anyNumberOfTimes(/[ ]*\n/),/\2[^\n]+\n?/)))},{begin:"<%[%=-]?",end:"[%-]?%>",subLanguage:"ruby",excludeBegin:!0,excludeEnd:!0,relevance:0},{className:"type",begin:"!\\w+!"+i},{className:"type",begin:"!<"+i+">"},{className:"type",begin:"!"+i},{className:"type",begin:"!!"+i},{scope:"meta",match:n.concat("&",s),"on:begin":c},{scope:"meta",match:n.concat(/\*/,s),"on:begin":c},{className:"bullet",begin:"-(?=[ ]|$)",relevance:0},e.HASH_COMMENT_MODE,{beginKeywords:t,keywords:{literal:t}},{className:"number",begin:"\\b[0-9]{4}(-[0-9][0-9]){0,2}([Tt \\t][0-9][0-9]?(:[0-9][0-9]){2})?(\\.[0-9]*)?([ \\t])*(Z|[-+][0-9][0-9]?(:[0-9][0-9])?)?\\b"},{className:"number",begin:e.C_NUMBER_RE+"\\b",relevance:0},l,p,{className:"string",relevance:0,begin:/''/,end:/''/,contains:[{match:/''''/,scope:"char.escape",relevance:0}]},o],b=[...h];return b.pop(),b.push(d),m.contains=b,{name:"YAML",case_insensitive:!0,aliases:["yml"],contains:h}}})(),gn=Mt;var At=(()=>{"use strict";return e=>{let n=e.regex;function t(d,m){if(d.index>0){let p=d.input[d.index-1];if(/[\w.]/.test(p))return void m.ignoreMatch()}let l=d.input.slice(d.index+d[0].length,d.index+d[0].length+2);/^\.\d$/.test(l)&&m.ignoreMatch()}let i={scope:"number",relevance:0,variants:[{begin:/([+-]+)?[\d]+_[\d_]+/,"on:begin":t},{begin:e.NUMBER_RE,"on:begin":t}]},s=e.COMMENT();s.variants=[{begin:/;/,end:/$/},{begin:/#/,end:/$/}];let a={className:"variable",variants:[{begin:/\$[\w\d"][\w\d_]*/},{begin:/\$\{(.*?)\}/}]},c={className:"literal",begin:/\bon|off|true|false|yes|no\b/},r={className:"string",contains:[e.BACKSLASH_ESCAPE],variants:[{begin:"''''''",end:"''''''",relevance:10},{begin:''"""'',end:''"""'',relevance:10},{begin:''"'',end:''"''},{begin:"''",end:"''"}]},g={begin:/\[/,end:/\]/,contains:[s,c,a,r,i,"self"],relevance:0},o=n.either(/[A-Za-z0-9_-]+/,/"(\\"|[^"])*"/,/''[^'']*''/);return{name:"TOML, also INI",aliases:["toml"],case_insensitive:!0,illegal:/\S/,contains:[s,{className:"section",begin:/\[+/,end:/\]+/},{begin:n.concat(o,"(\\s*\\.\\s*",o,")*",n.lookahead(/\s*=\s*[^#\s]/)),className:"attr",starts:{end:/$/,contains:[s,g,c,a,r,i]}}]}}})(),un=At;var St=(()=>{"use strict";return e=>{let n=e.regex,t="([a-zA-Z_]\\w*[!?=]?|[-+~]@|<<|>>|=~|===?|<=>|[<>]=?|\\*\\*|[-/+%^&*~`|]|\\[\\]=?)",i=n.either(/\b([A-Z]+[a-z0-9]+)+/,/\b([A-Z]+[a-z0-9]+)+[A-Z]+/),s=n.concat(i,/(::\w+)*/),a={"variable.constant":["__FILE__","__LINE__","__ENCODING__"],"variable.language":["self","super"],keyword:["alias","and","begin","BEGIN","break","case","class","defined","do","else","elsif","end","END","ensure","for","if","in","module","next","not","or","redo","require","rescue","retry","return","then","undef","unless","until","when","while","yield","include","extend","prepend","public","private","protected","raise","throw"],built_in:["proc","lambda","attr_accessor","attr_reader","attr_writer","define_method","private_constant","module_function"],literal:["true","false","nil"]},c={className:"doctag",begin:"@[A-Za-z]+"},r={begin:"#<",end:">"},g=[e.COMMENT("#","$",{contains:[c]}),e.COMMENT("^=begin","^=end",{contains:[c],relevance:10}),e.COMMENT("^__END__",e.MATCH_NOTHING_RE)],o={className:"subst",begin:/#\{/,end:/\}/,keywords:a},d={className:"string",contains:[e.BACKSLASH_ESCAPE,o],variants:[{begin:/''/,end:/''/},{begin:/"/,end:/"/},{begin:/`/,end:/`/},{begin:/%[qQwWx]?\(/,end:/\)/},{begin:/%[qQwWx]?\[/,end:/\]/},{begin:/%[qQwWx]?\{/,end:/\}/},{begin:/%[qQwWx]?</,end:/>/},{begin:/%[qQwWx]?\//,end:/\//},{begin:/%[qQwWx]?%/,end:/%/},{begin:/%[qQwWx]?-/,end:/-/},{begin:/%[qQwWx]?\|/,end:/\|/},{begin:/\B\?(\\\d{1,3})/},{begin:/\B\?(\\x[A-Fa-f0-9]{1,2})/},{begin:/\B\?(\\u\{?[A-Fa-f0-9]{1,6}\}?)/},{begin:/\B\?(\\M-\\C-|\\M-\\c|\\c\\M-|\\M-|\\C-\\M-)[\x20-\x7e]/},{begin:/\B\?\\(c|C-)[\x20-\x7e]/},{begin:/\B\?\\?\S/},{begin:n.concat(/<<[-~]?''?/,n.lookahead(/(\w+)(?=\W)[^\n]*\n(?:[^\n]*\n)*?\s*\1\b/)),contains:[e.END_SAME_AS_BEGIN({begin:/(\w+)/,end:/(\w+)/,contains:[e.BACKSLASH_ESCAPE,o]})]}]},m="[0-9](_?[0-9])*",l={className:"number",relevance:0,variants:[{begin:`\\b([1-9](_?[0-9])*|0)(\\.(${m}))?([eE][+-]?(${m})|r)?i?\\b`},{begin:"\\b0[dD][0-9](_?[0-9])*r?i?\\b"},{begin:"\\b0[bB][0-1](_?[0-1])*r?i?\\b"},{begin:"\\b0[oO][0-7](_?[0-7])*r?i?\\b"},{begin:"\\b0[xX][0-9a-fA-F](_?[0-9a-fA-F])*r?i?\\b"},{begin:"\\b0(_?[0-7])+r?i?\\b"}]},p=[e.BACKSLASH_ESCAPE,o,{begin:/\[/,end:/\]/,contains:[e.BACKSLASH_ESCAPE]},{begin:/\{/,end:/\}/,contains:["self",e.BACKSLASH_ESCAPE,o]}],h={variants:[{match:/\(\)/},{className:"params",begin:/\(/,end:/(?=\))/,excludeBegin:!0,endsParent:!0,keywords:a}]},b=[d,{variants:[{match:[/class\s+/,s,/\s+<\s+/,s]},{match:[/\b(class|module)\s+/,s]}],scope:{2:"title.class",4:"title.class.inherited"},keywords:a},{match:[/(include|extend)\s+/,s],scope:{2:"title.class"},keywords:a},{relevance:0,match:[s,/\.new[. (]/],scope:{1:"title.class"}},{relevance:0,match:/\b[A-Z][A-Z_0-9]+\b/,className:"variable.constant"},{relevance:0,match:i,scope:"title.class"},{match:[/def/,/\s+/,t],scope:{1:"keyword",3:"title.function"},contains:[h]},{scope:"regexp",contains:p,illegal:/\n/,variants:[{begin:/%r\{/,end:/\}[a-z]*/},{begin:/%r\(/,end:/\)[a-z]*/},{begin:/%r!/,end:/![a-z]*/},{begin:/%r\[/,end:/\][a-z]*/}]},{begin:"::"},{scope:"symbol",begin:n.concat(e.UNDERSCORE_IDENT_RE,/(!|\?)?:(?!:)/),relevance:0},{className:"symbol",begin:":(?!\\s)",contains:[d,{begin:t}],relevance:0},l,{className:"variable",begin:"(\\$\\W)|((\\$|@@?)(\\w+))(?=[^@$?])(?![A-Za-z])(?![@$?''])"},{className:"params",begin:/\|(?!=)/,end:/\|/,excludeBegin:!0,excludeEnd:!0,relevance:0,keywords:a},{begin:"("+e.RE_STARTERS_RE+"|unless)\\s*",keywords:"unless",contains:[{scope:"regexp",contains:p,illegal:/\n/,variants:[{begin:"/",end:"/[a-z]*"}]}].concat(r,g),relevance:0}].concat(r,g);o.contains=b,h.contains=b;let _=[{begin:/^[^\S\r\n\u2028\u2029]*=>/,starts:{end:"$",keywords:{literal:a.literal},contains:b}},{className:"meta.prompt",begin:"^([>?]>|[\\w#]+\\(\\w+\\):\\d+:\\d+[>*]|(\\w+-)?\\d+\\.\\d+\\.\\d+(p\\d+)?[^\\d][^>]+>)(?=[ ])",starts:{end:"$",keywords:a,contains:b}}];return g.unshift(r),{name:"Ruby",aliases:["rb","gemspec","podspec","thor","irb"],keywords:a,illegal:/\/\*/,contains:[e.SHEBANG({binary:"ruby"})].concat(_).concat(g).concat(b)}}})(),bn=St;var Ct=(()=>{"use strict";return e=>{let n=e.regex,t=/(?![A-Za-z0-9])(?![$])/,i=n.concat(/[a-zA-Z_\x7f-\xff][a-zA-Z0-9_\x7f-\xff]*/,t),s=n.concat(/(\\?[A-Z][a-z0-9_\x7f-\xff]+|\\?[A-Z]+(?=[A-Z][a-z0-9_\x7f-\xff])){1,}/,t),a=n.concat(/[A-Z]+/,t),c={scope:"variable",match:"\\$+"+i},r=/$|(?=\?>)/,g=e.COMMENT("//",r),o=e.COMMENT("#",r),d={scope:"subst",variants:[{begin:/\$\w+/},{begin:/\{\$/,end:/\}/}]},m=e.inherit(e.APOS_STRING_MODE,{illegal:null}),l=`[ \t
]`,p={scope:"string",variants:[e.inherit(e.QUOTE_STRING_MODE,{illegal:null,contains:e.QUOTE_STRING_MODE.contains.concat(d)}),m,{begin:/<<<[ \t]*(?:(\w+)|"(\w+)")\n/,end:/[ \t]*(\w+)\b/,contains:e.QUOTE_STRING_MODE.contains.concat(d),"on:begin":(L,P)=>{P.data._beginMatch=L[1]||L[2]},"on:end":(L,P)=>{P.data._beginMatch!==L[1]&&P.ignoreMatch()}},e.END_SAME_AS_BEGIN({begin:/<<<[ \t]*''(\w+)''\n/,end:/[ \t]*(\w+)\b/})]},h={scope:"number",variants:[{begin:"\\b0[bB][01]+(?:_[01]+)*\\b"},{begin:"\\b0[oO][0-7]+(?:_[0-7]+)*\\b"},{begin:"\\b0[xX][\\da-fA-F]+(?:_[\\da-fA-F]+)*\\b"},{begin:"(?:\\b\\d+(?:_\\d+)*(\\.(?:\\d+(?:_\\d+)*))?|\\B\\.\\d+)(?:[eE][+-]?\\d+)?"}],relevance:0},b=["false","null","true"],_=["__CLASS__","__DIR__","__FILE__","__FUNCTION__","__COMPILER_HALT_OFFSET__","__LINE__","__METHOD__","__NAMESPACE__","__TRAIT__","die","echo","exit","include","include_once","print","require","require_once","array","abstract","and","as","binary","bool","boolean","break","callable","case","catch","class","clone","const","continue","declare","default","do","double","else","elseif","empty","enddeclare","endfor","endforeach","endif","endswitch","endwhile","enum","eval","extends","final","finally","float","for","foreach","from","global","goto","if","implements","instanceof","insteadof","int","integer","interface","isset","iterable","list","match|0","mixed","new","never","object","or","private","protected","public","readonly","real","return","string","switch","throw","trait","try","unset","use","var","void","while","xor","yield"],v=["Error|0","AppendIterator","ArgumentCountError","ArithmeticError","ArrayIterator","ArrayObject","AssertionError","BadFunctionCallException","BadMethodCallException","CachingIterator","CallbackFilterIterator","CompileError","Countable","DirectoryIterator","DivisionByZeroError","DomainException","EmptyIterator","ErrorException","Exception","FilesystemIterator","FilterIterator","GlobIterator","InfiniteIterator","InvalidArgumentException","IteratorIterator","LengthException","LimitIterator","LogicException","MultipleIterator","NoRewindIterator","OutOfBoundsException","OutOfRangeException","OuterIterator","OverflowException","ParentIterator","ParseError","RangeException","RecursiveArrayIterator","RecursiveCachingIterator","RecursiveCallbackFilterIterator","RecursiveDirectoryIterator","RecursiveFilterIterator","RecursiveIterator","RecursiveIteratorIterator","RecursiveRegexIterator","RecursiveTreeIterator","RegexIterator","RuntimeException","SeekableIterator","SplDoublyLinkedList","SplFileInfo","SplFileObject","SplFixedArray","SplHeap","SplMaxHeap","SplMinHeap","SplObjectStorage","SplObserver","SplPriorityQueue","SplQueue","SplStack","SplSubject","SplTempFileObject","TypeError","UnderflowException","UnexpectedValueException","UnhandledMatchError","ArrayAccess","BackedEnum","Closure","Fiber","Generator","Iterator","IteratorAggregate","Serializable","Stringable","Throwable","Traversable","UnitEnum","WeakReference","WeakMap","Directory","__PHP_Incomplete_Class","parent","php_user_filter","self","static","stdClass"],w={keyword:_,literal:(L=>{let P=[];return L.forEach(q=>{P.push(q),q.toLowerCase()===q?P.push(q.toUpperCase()):P.push(q.toLowerCase())}),P})(b),built_in:v},u=L=>L.map(P=>P.replace(/\|\d+$/,"")),f={variants:[{match:[/new/,n.concat(l,"+"),n.concat("(?!",u(v).join("\\b|"),"\\b)"),s],scope:{1:"keyword",4:"title.class"}}]},N=n.concat(i,"\\b(?!\\()"),k={variants:[{match:[n.concat(/::/,n.lookahead(/(?!class\b)/)),N],scope:{2:"variable.constant"}},{match:[/::/,/class/],scope:{2:"variable.language"}},{match:[s,n.concat(/::/,n.lookahead(/(?!class\b)/)),N],scope:{1:"title.class",3:"variable.constant"}},{match:[s,n.concat("::",n.lookahead(/(?!class\b)/))],scope:{1:"title.class"}},{match:[s,/::/,/class/],scope:{1:"title.class",3:"variable.language"}}]},E={scope:"attr",match:n.concat(i,n.lookahead(":"),n.lookahead(/(?!::)/))},A={relevance:0,begin:/\(/,end:/\)/,keywords:w,contains:[E,c,k,e.C_BLOCK_COMMENT_MODE,g,o,p,h,f]},C={relevance:0,match:[/\b/,n.concat("(?!fn\\b|function\\b|",u(_).join("\\b|"),"|",u(v).join("\\b|"),"\\b)"),i,n.concat(l,"*"),n.lookahead(/(?=\()/)],scope:{3:"title.function.invoke"},contains:[A]};A.contains.push(C);let D=[E,k,e.C_BLOCK_COMMENT_MODE,g,o,p,h,f],M={begin:n.concat(/#\[\s*\\?/,n.either(s,a)),beginScope:"meta",end:/]/,endScope:"meta",keywords:{literal:b,keyword:["new","array"]},contains:[{begin:/\[/,end:/]/,keywords:{literal:b,keyword:["new","array"]},contains:["self",...D]},...D,{scope:"meta",variants:[{match:s},{match:a}]}]};return{case_insensitive:!1,keywords:w,contains:[M,o,g,e.COMMENT("/\\*","\\*/",{contains:[{scope:"doctag",match:"@[A-Za-z]+"}]}),{match:/__halt_compiler\(\);/,keywords:"__halt_compiler",starts:{scope:"comment",end:e.MATCH_NOTHING_RE,contains:[{match:/\?>/,scope:"meta",endsParent:!0}]}},{scope:"meta",variants:[{begin:/<\?php/,relevance:10},{begin:/<\?=/},{begin:/<\?/,relevance:.1},{begin:/\?>/}]},{scope:"variable.language",match:/\$this\b/},c,C,k,{match:[/const/,/\s/,i],scope:{1:"keyword",3:"variable.constant"}},f,{scope:"function",relevance:0,beginKeywords:"fn function",end:/[;{]/,excludeEnd:!0,illegal:"[$%\\[]",contains:[{beginKeywords:"use"},e.UNDERSCORE_TITLE_MODE,{begin:"=>",endsParent:!0},{scope:"params",begin:"\\(",end:"\\)",excludeBegin:!0,excludeEnd:!0,keywords:w,contains:["self",M,c,k,e.C_BLOCK_COMMENT_MODE,g,o,p,h]}]},{scope:"class",variants:[{beginKeywords:"enum",illegal:/[($"]/},{beginKeywords:"class interface trait",illegal:/[:($"]/}],relevance:0,end:/\{/,excludeEnd:!0,contains:[{beginKeywords:"extends implements"},e.UNDERSCORE_TITLE_MODE]},{beginKeywords:"namespace",relevance:0,end:";",illegal:/[.'']/,contains:[e.inherit(e.UNDERSCORE_TITLE_MODE,{scope:"title.class"})]},{beginKeywords:"use",relevance:0,end:";",contains:[{match:/\b(as|const|function)\b/,scope:"keyword"},e.UNDERSCORE_TITLE_MODE]},p,h]}}})(),mn=Ct;var Tt=(()=>{"use strict";function e(E){return E?typeof E=="string"?E:E.source:null}function n(E){return i("(?=",E,")")}function t(E){return i("(?!",E,")")}function i(...E){return E.map(A=>e(A)).join("")}function s(...E){return"("+((C=>{let D=C[C.length-1];return typeof D=="object"&&D.constructor===Object?(C.splice(C.length-1,1),D):{}})(E).capture?"":"?:")+E.map(C=>e(C)).join("|")+")"}RegExp(s(/\[(?:[^\\\]]|\\.)*\]/,/\(\?<(?![=!])[^>]+>/,/\(\?''[^'']+''/,/\(\??/,/\\([1-9][0-9]*)/,/\\./));let a=E=>i(/\b/,E,/\w$/.test(E)?/\b/:/\B/),c=["Protocol","Type"].map(a),r=["init","self"].map(a),g=["Any","Self"],o=["actor","any","associatedtype","async","await",/as\?/,/as!/,"as","borrowing","break","case","catch","class","consume","consuming","continue","convenience","copy","default","defer","deinit","didSet","distributed","do","dynamic","each","else","enum","extension","fallthrough",/fileprivate\(set\)/,"fileprivate","final","for","func","get","guard","if","import","indirect","infix",/init\?/,/init!/,"inout",/internal\(set\)/,"internal","in","is","isolated","nonisolated","lazy","let","macro","mutating","nonmutating",/open\(set\)/,"open","operator","optional","override","package","postfix","precedencegroup","prefix",/private\(set\)/,"private","protocol",/public\(set\)/,"public","repeat","required","rethrows","return","set","some","static","struct","subscript","super","switch","throws","throw",/try\?/,/try!/,"try","typealias",/unowned\(safe\)/,/unowned\(unsafe\)/,"unowned","var","weak","where","while","willSet"],d=["false","nil","true"],m=["assignment","associativity","higherThan","left","lowerThan","none","right"],l=["#colorLiteral","#column","#dsohandle","#else","#elseif","#endif","#error","#file","#fileID","#fileLiteral","#filePath","#function","#if","#imageLiteral","#keyPath","#line","#selector","#sourceLocation","#warning"],p=["abs","all","any","assert","assertionFailure","debugPrint","dump","fatalError","getVaList","isKnownUniquelyReferenced","max","min","numericCast","pointwiseMax","pointwiseMin","precondition","preconditionFailure","print","readLine","repeatElement","sequence","stride","swap","swift_unboxFromSwiftValueWithType","transcode","type","unsafeBitCast","unsafeDowncast","withExtendedLifetime","withUnsafeMutablePointer","withUnsafePointer","withVaList","withoutActuallyEscaping","zip"],h=s(/[/=\-+!*%<>&|^~?]/,/[\u00A1-\u00A7]/,/[\u00A9\u00AB]/,/[\u00AC\u00AE]/,/[\u00B0\u00B1]/,/[\u00B6\u00BB\u00BF\u00D7\u00F7]/,/[\u2016-\u2017]/,/[\u2020-\u2027]/,/[\u2030-\u203E]/,/[\u2041-\u2053]/,/[\u2055-\u205E]/,/[\u2190-\u23FF]/,/[\u2500-\u2775]/,/[\u2794-\u2BFF]/,/[\u2E00-\u2E7F]/,/[\u3001-\u3003]/,/[\u3008-\u3020]/,/[\u3030]/),b=s(h,/[\u0300-\u036F]/,/[\u1DC0-\u1DFF]/,/[\u20D0-\u20FF]/,/[\uFE00-\uFE0F]/,/[\uFE20-\uFE2F]/),_=i(h,b,"*"),v=s(/[a-zA-Z_]/,/[\u00A8\u00AA\u00AD\u00AF\u00B2-\u00B5\u00B7-\u00BA]/,/[\u00BC-\u00BE\u00C0-\u00D6\u00D8-\u00F6\u00F8-\u00FF]/,/[\u0100-\u02FF\u0370-\u167F\u1681-\u180D\u180F-\u1DBF]/,/[\u1E00-\u1FFF]/,/[\u200B-\u200D\u202A-\u202E\u203F-\u2040\u2054\u2060-\u206F]/,/[\u2070-\u20CF\u2100-\u218F\u2460-\u24FF\u2776-\u2793]/,/[\u2C00-\u2DFF\u2E80-\u2FFF]/,/[\u3004-\u3007\u3021-\u302F\u3031-\u303F\u3040-\uD7FF]/,/[\uF900-\uFD3D\uFD40-\uFDCF\uFDF0-\uFE1F\uFE30-\uFE44]/,/[\uFE47-\uFEFE\uFF00-\uFFFD]/),w=s(v,/\d/,/[\u0300-\u036F\u1DC0-\u1DFF\u20D0-\u20FF\uFE20-\uFE2F]/),u=i(v,w,"*"),f=i(/[A-Z]/,w,"*"),N=["attached","autoclosure",i(/convention\(/,s("swift","block","c"),/\)/),"discardableResult","dynamicCallable","dynamicMemberLookup","escaping","freestanding","frozen","GKInspectable","IBAction","IBDesignable","IBInspectable","IBOutlet","IBSegueAction","inlinable","main","nonobjc","NSApplicationMain","NSCopying","NSManaged",i(/objc\(/,u,/\)/),"objc","objcMembers","propertyWrapper","requires_stored_property_inits","resultBuilder","Sendable","testable","UIApplicationMain","unchecked","unknown","usableFromInline","warn_unqualified_access"],k=["iOS","iOSApplicationExtension","macOS","macOSApplicationExtension","macCatalyst","macCatalystApplicationExtension","watchOS","watchOSApplicationExtension","tvOS","tvOSApplicationExtension","swift"];return E=>{let A=/[^\S\r\n]*\(/,C={match:/\s+/,relevance:0},D=E.COMMENT("/\\*","\\*/",{contains:["self"]}),M=[E.C_LINE_COMMENT_MODE,D],L={match:[/\./,s(...c,...r)],className:{2:"keyword"}},P={match:[/\./,s(...o.map(a)),t(A)],scope:{2:"property"}},q=o.filter(F=>typeof F=="string").concat(["_|0"]),ae={variants:[{className:"keyword",match:s(...o.filter(F=>typeof F!="string").concat(g).map(a),...r)}]},W={$pattern:s(/\b\w+/,/#\w+/),keyword:q.concat(l),literal:d},G=[L,P,ae],Y={scope:"built_in",match:i(/\b/,s(...p),n(A))},Z={match:/->/,relevance:0},J=[Z,{className:"operator",relevance:0,variants:[{match:_},{match:`\\.(\\.|${b})+`}]}],U="([0-9]_*)+",B="([0-9a-fA-F]_*)+",O={className:"number",relevance:0,variants:[{match:`\\b(${U})(\\.(${U}))?([eE][+-]?(${U}))?\\b`},{match:`\\b0x(${B})(\\.(${B}))?([pP][+-]?(${U}))?\\b`},{match:/\b0o([0-7]_*)+\b/},{match:/\b0b([01]_*)+\b/}]},X=(F="")=>({className:"subst",variants:[{match:i(/\\/,F,/[0\\tnr"'']/)},{match:i(/\\/,F,/u\{[0-9a-fA-F]{1,8}\}/)}]}),$=(F="")=>({className:"subst",match:i(/\\/,F,/[\t ]*(?:[\r\n]|\r\n)/)}),T=(F="")=>({className:"subst",label:"interpol",begin:i(/\\/,F,/\(/),end:/\)/}),H=(F="")=>({begin:i(F,/"""/),end:i(/"""/,F),contains:[X(F),$(F),T(F)]}),K=(F="")=>({begin:i(F,/"/),end:i(/"/,F),contains:[X(F),T(F)]}),Q={className:"string",variants:[H(),H("#"),H("##"),H("###"),K(),K("#"),K("##"),K("###")]},ee=[E.BACKSLASH_ESCAPE,{begin:/\[/,end:/\]/,relevance:0,contains:[E.BACKSLASH_ESCAPE]}],y={begin:/\/[^\s](?=[^/\n]*\/)/,end:/\//,contains:ee},x=F=>{let ue=i(F,/\//),ce=i(/\//,F);return{begin:ue,end:ce,contains:[...ee,{scope:"comment",begin:`#(?!.*${ce})`,end:/$/}]}},z={scope:"regexp",variants:[x("###"),x("##"),x("#"),y]},R={match:i(/`/,u,/`/)},j=[R,{className:"variable",match:/\$\d+/},{className:"variable",match:`\\$${w}+`}],I=[{match:/(@|#(un)?)available/,scope:"keyword",starts:{contains:[{begin:/\(/,end:/\)/,keywords:k,contains:[...J,O,Q]}]}},{scope:"keyword",match:i(/@/,s(...N),n(s(/\(/,/\s+/)))},{scope:"meta",match:i(/@/,u)}],V={match:n(/\b[A-Z]/),relevance:0,contains:[{className:"type",match:i(/(AV|CA|CF|CG|CI|CL|CM|CN|CT|MK|MP|MTK|MTL|NS|SCN|SK|UI|WK|XC)/,w,"+")},{className:"type",match:f,relevance:0},{match:/[?!]+/,relevance:0},{match:/\.\.\./,relevance:0},{match:i(/\s+&\s+/,n(f)),relevance:0}]},ne={begin:/</,end:/>/,keywords:W,contains:[...M,...G,...I,Z,V]};V.contains.push(ne);let oe={begin:/\(/,end:/\)/,relevance:0,keywords:W,contains:["self",{match:i(u,/\s*:/),keywords:"_|0",relevance:0},...M,z,...G,Y,...J,O,Q,...j,...I,V]},_e={begin:/</,end:/>/,keywords:"repeat each",contains:[...M,V]},Me={begin:/\(/,end:/\)/,keywords:W,contains:[{begin:s(n(i(u,/\s*:/)),n(i(u,/\s+/,u,/\s*:/))),end:/:/,relevance:0,contains:[{className:"keyword",match:/\b_\b/},{className:"params",match:u}]},...M,...G,...J,O,Q,...I,V,oe],endsParent:!0,illegal:/["'']/},ge=s(R.match,u,_),Tn={match:[/(func|macro)/,/\s+/,ge],className:{1:"keyword",3:"title.function"},contains:[_e,Me,C],illegal:[/\[/,/%/]},Rn={match:[/\b(?:subscript|init[?!]?)/,/\s*(?=[<(])/],className:{1:"keyword"},contains:[_e,Me,C],illegal:/\[|%/},Dn={match:[/operator/,/\s+/,_],className:{1:"keyword",3:"title"}},In={begin:[/precedencegroup/,/\s+/,f],className:{1:"keyword",3:"title"},contains:[V],keywords:[...m,...d],end:/}/},Ln={begin:[/\b(struct|protocol|class|extension|enum|actor)/,/\s+/,u,/\s*/],beginScope:{1:"keyword",3:"title.class"},keywords:W,contains:[_e,...G,{begin:/:/,end:/\{/,keywords:W,contains:[{scope:"title.class.inherited",match:f},...G],relevance:0}]},Bn=[...o,...p],zn={variants:[{match:[/\./,ge,n(A)],scope:{2:"title.function.invoke"}},{match:[/\./,ge,t(A)],scope:{2:"property"}},{scope:"title.function.invoke",match:i(s(/\b/,/#/),(Ae=Bn.map(F=>i(F,A)),t(s(...Ae))),ge,n(A))},{scope:"title.function.invoke",match:i(R.match,n(A))}]};var Ae;for(let F of Q.variants){let ue=F.contains.find($n=>$n.label==="interpol");ue.keywords=W;let ce=[...G,Y,...J,O,Q,...j];ue.contains=[...ce,{begin:/\(/,end:/\)/,contains:["self",...ce]}]}return{name:"Swift",keywords:W,contains:[...M,Tn,Rn,{match:[/\bclass\b/,/\s+/,/func\b/,/\s+/,/\b[A-Za-z_][A-Za-z0-9_]*\b/],scope:{1:"keyword",3:"keyword",5:"title.function"}},{match:[/\bclass\b/,/\s+/,/var\b/],scope:{1:"keyword",3:"keyword"}},Ln,Dn,In,{beginKeywords:"import",end:/$/,contains:[...M],relevance:0},z,...G,Y,...J,O,Q,...I,V,oe,zn,...j]}}})(),pn=Tt;var Rt=(()=>{"use strict";return e=>{let n={keyword:"abstract as val var vararg get set class object open private protected public noinline crossinline dynamic final enum if else do while for when throw try catch finally import package is in fun override companion reified inline lateinit init interface annotation data sealed internal infix operator out by constructor super tailrec where const inner suspend typealias external expect actual",built_in:"Byte Short Char Int Long Boolean Float Double Void Unit Nothing",literal:"true false null"},t={className:"symbol",begin:e.UNDERSCORE_IDENT_RE+"@"},i={className:"subst",begin:/\$\{/,end:/\}/,contains:[e.C_NUMBER_MODE]},s={className:"variable",begin:"\\$"+e.UNDERSCORE_IDENT_RE},a={className:"string",variants:[{begin:''"""'',end:''"""(?=[^"])'',contains:[s,i]},{begin:"''",end:"''",illegal:/\n/,contains:[e.BACKSLASH_ESCAPE]},{begin:''"'',end:''"'',illegal:/\n/,contains:[e.BACKSLASH_ESCAPE,s,i]}]};i.contains.push(a);let c={className:"meta",begin:"@(?:file|property|field|get|set|receiver|param|setparam|delegate)\\s*:(?:\\s*"+e.UNDERSCORE_IDENT_RE+")?"},r={className:"meta",begin:"@"+e.UNDERSCORE_IDENT_RE,contains:[{begin:/\(/,end:/\)/,contains:[e.inherit(a,{className:"string"}),"self"]}]},g="[0-9](_*[0-9])*",o=`\\.(${g})`,d={scope:"number",variants:[{match:`(\\b(${g})((${o})|\\.)?|(${o}))[eE][+-]?(${g})[fF]?\\b`},{match:`\\b(${g})((${o})[fF]?\\b|\\.([fF]\\b)?)`},{match:`(${o})[fF]?\\b`},{match:`\\b(${g})[fF]\\b`},{match:/\b(0|[1-9](_*[0-9])*)[uU]?L?\b/},{match:/\b0[xX]([0-9a-fA-F](_*[0-9a-fA-F])*)[uU]?L?\b/},{match:/\b0[bB][01](_*[01])*[uU]?L?\b/}]},m=e.COMMENT("/\\*","\\*/",{contains:[e.C_BLOCK_COMMENT_MODE]}),l={variants:[{className:"type",begin:e.UNDERSCORE_IDENT_RE},{begin:/\(/,end:/\)/,contains:[]}]},p=l;return p.variants[1].contains=[l],l.variants[1].contains=[p],{name:"Kotlin",aliases:["kt","kts","ktm","ktx"],keywords:n,contains:[e.COMMENT("/\\*\\*","\\*/",{relevance:0,contains:[{className:"doctag",begin:"@[A-Za-z]+"}]}),e.C_LINE_COMMENT_MODE,m,{className:"keyword",begin:/\b(break|continue|return|this)\b/,starts:{contains:[{className:"symbol",begin:/@\w+/}]}},t,c,r,{className:"function",beginKeywords:"fun",end:"[(]|$",returnBegin:!0,excludeEnd:!0,keywords:n,relevance:5,contains:[{begin:e.UNDERSCORE_IDENT_RE+"\\s*\\(",returnBegin:!0,relevance:0,contains:[e.UNDERSCORE_TITLE_MODE]},{className:"type",begin:/</,end:/>/,keywords:"reified",relevance:0},{className:"params",begin:/\(/,end:/\)/,endsParent:!0,keywords:n,relevance:0,contains:[{begin:/:/,end:/[=,\/]/,endsWithParent:!0,contains:[l,e.C_LINE_COMMENT_MODE,m],relevance:0},e.C_LINE_COMMENT_MODE,m,c,r,a,e.C_NUMBER_MODE]},m]},{begin:[/class|interface|trait/,/\s+/,e.UNDERSCORE_IDENT_RE],beginScope:{3:"title.class"},keywords:"class interface trait",end:/[:\{(]|$/,excludeEnd:!0,illegal:"extends implements",contains:[{beginKeywords:"public protected internal private constructor"},e.UNDERSCORE_TITLE_MODE,{className:"type",begin:/</,end:/>/,excludeBegin:!0,excludeEnd:!0,relevance:0},{className:"type",begin:/[,:]\s*/,end:/[<\(,){\s]|$/,excludeBegin:!0,returnEnd:!0},c,r]},a,{className:"meta",begin:"^#!/usr/bin/env",end:"$",illegal:`
`},d]}}})(),hn=Rt;var Dt=(()=>{"use strict";return e=>{let n="\\[=*\\[",t="\\]=*\\]",i={begin:n,end:t,contains:["self"]},s=[e.COMMENT("--(?!"+n+")","$"),e.COMMENT("--"+n,t,{contains:[i],relevance:10})];return{name:"Lua",aliases:["pluto"],keywords:{$pattern:e.UNDERSCORE_IDENT_RE,literal:"true false nil",keyword:"and break do else elseif end for goto if in local global not or repeat return then until while",built_in:"_G _ENV _VERSION __index __newindex __mode __call __metatable __tostring __len __gc __add __sub __mul __div __mod __pow __concat __unm __eq __lt __le assert collectgarbage dofile error getfenv getmetatable ipairs load loadfile loadstring module next pairs pcall print rawequal rawget rawset require select setfenv setmetatable tonumber tostring type unpack xpcall arg self coroutine resume yield status wrap create running debug getupvalue debug sethook getmetatable gethook setmetatable setlocal traceback setfenv getinfo setupvalue getlocal getregistry getfenv io lines write close flush open output type read stderr stdin input stdout popen tmpfile math log max acos huge ldexp pi cos tanh pow deg tan cosh sinh random randomseed frexp ceil floor rad abs sqrt modf asin min mod fmod log10 atan2 exp sin atan os exit setlocale date getenv difftime remove time clock tmpname rename execute package preload loadlib loaded loaders cpath config path seeall string sub upper len gfind rep find match char dump gmatch reverse byte format gsub lower table setn insert getn foreachi maxn foreach concat sort remove"},contains:s.concat([{className:"function",beginKeywords:"function",end:"\\)",contains:[e.inherit(e.TITLE_MODE,{begin:"([_a-zA-Z]\\w*\\.)*([_a-zA-Z]\\w*:)?[_a-zA-Z]\\w*"}),{className:"params",begin:"\\(",endsWithParent:!0,contains:s}].concat(s)},e.C_NUMBER_MODE,e.APOS_STRING_MODE,e.QUOTE_STRING_MODE,{className:"string",begin:n,end:t,contains:[i],relevance:5}])}}})(),fn=Dt;var It=(()=>{"use strict";return e=>({name:"Dockerfile",aliases:["docker"],case_insensitive:!0,keywords:["from","maintainer","expose","env","arg","user","onbuild","stopsignal"],contains:[e.HASH_COMMENT_MODE,e.APOS_STRING_MODE,e.QUOTE_STRING_MODE,e.NUMBER_MODE,{beginKeywords:"run cmd entrypoint volume add copy workdir label healthcheck shell",starts:{end:/[^\\]$/,subLanguage:"bash"}}],illegal:"</"})})(),_n=It;var Lt=(()=>{"use strict";return e=>{let n={className:"variable",variants:[{begin:"\\$\\("+e.UNDERSCORE_IDENT_RE+"\\)",contains:[e.BACKSLASH_ESCAPE]},{begin:/\$[@%<?\^\+\*]/}]},t={className:"string",begin:/"/,end:/"/,contains:[e.BACKSLASH_ESCAPE,n]},i={className:"variable",begin:/\$\([\w-]+\s/,end:/\)/,keywords:{built_in:"subst patsubst strip findstring filter filter-out sort word wordlist firstword lastword dir notdir suffix basename addsuffix addprefix join wildcard realpath abspath error warning shell origin flavor foreach if or and call eval file value"},contains:[n,t]},s={begin:"^"+e.UNDERSCORE_IDENT_RE+"\\s*(?=[:+?]?=)"},a={className:"section",begin:/^[^\s]+:/,end:/$/,contains:[n]};return{name:"Makefile",aliases:["mk","mak","make"],keywords:{$pattern:/[\w-]+/,keyword:"define endef undefine ifdef ifndef ifeq ifneq else endif include -include sinclude override export unexport private vpath"},contains:[e.HASH_COMMENT_MODE,n,t,i,s,{className:"meta",begin:/^\.PHONY:/,end:/$/,keywords:{$pattern:/[\.\w]+/,keyword:".PHONY"}},a]}}})(),En=Lt;var Bt=(()=>{"use strict";return e=>{let n=e.regex;return{name:"Diff",aliases:["patch"],contains:[{className:"meta",relevance:10,match:n.either(/^@@ +-\d+,\d+ +\+\d+,\d+ +@@/,/^@@ +-\d+ +\+\d+,\d+ +@@/,/^@@ +-\d+,\d+ +\+\d+ +@@/,/^@@ +-\d+ +\+\d+ +@@/,/^\*\*\* +\d+,\d+ +\*\*\*\*$/,/^--- +\d+,\d+ +----$/)},{className:"comment",variants:[{begin:n.either(/Index: /,/^index/,/={3,}/,/^-{3}/,/^\*{3} /,/^\+{3}/,/^diff --git/),end:/$/},{match:/^\*{15}$/}]},{className:"addition",begin:/^\+/,end:/$/},{className:"deletion",begin:/^-/,end:/$/},{className:"addition",begin:/^!/,end:/$/}]}}})(),vn=Bt;var zt=(()=>{"use strict";return e=>{let n=e.regex;return{name:"GraphQL",aliases:["gql"],case_insensitive:!0,disableAutodetect:!1,keywords:{keyword:["query","mutation","subscription","type","input","schema","directive","interface","union","scalar","fragment","enum","on"],literal:["true","false","null"]},contains:[e.HASH_COMMENT_MODE,e.QUOTE_STRING_MODE,e.NUMBER_MODE,{scope:"punctuation",match:/[.]{3}/,relevance:0},{scope:"punctuation",begin:/[\!\(\)\:\=\[\]\{\|\}]{1}/,relevance:0},{scope:"variable",begin:/\$/,end:/\W/,excludeEnd:!0,relevance:0},{scope:"meta",match:/@\w+/,excludeEnd:!0},{scope:"symbol",begin:n.concat(/[_A-Za-z][_0-9A-Za-z]*/,n.lookahead(/\s*:/)),relevance:0}],illegal:[/[;<'']/,/BEGIN/]}}})(),yn=zt;var $t=(()=>{"use strict";let e="\\\\(?:[\\da-fA-F]{6}(?=[\\da-fA-F])|[\\da-fA-F]{1,6}(?![\\da-fA-F]) ?|[^\\da-fA-F\\r\\n])",n=(l,p)=>"(?:"+l+"|"+e+")(?:"+p+"|"+e+")*",t=["svmin","svmax","lvmin","lvmax","dvmin","dvmax","cqmin","cqmax","vmin","vmax","dpcm","dppx","grad","turn","svw","svh","svi","svb","lvw","lvh","lvi","lvb","dvw","dvh","dvi","dvb","cqw","cqh","cqi","cqb","rem","dpi","kHz","deg","rad","em","ex","ch","vw","vh","vi","vb","cm","mm","in","pt","pc","px","Hz","ms","%","s"],i=["a","abbr","address","article","aside","audio","b","blockquote","body","button","canvas","caption","cite","code","dd","del","details","dfn","div","dl","dt","em","fieldset","figcaption","figure","footer","form","h1","h2","h3","h4","h5","h6","header","hgroup","html","i","iframe","img","input","ins","kbd","label","legend","li","main","mark","menu","nav","object","ol","optgroup","option","p","picture","q","quote","samp","section","select","source","span","strong","summary","sup","table","tbody","td","textarea","tfoot","th","thead","time","tr","ul","var","video","defs","g","marker","mask","pattern","svg","switch","symbol","feBlend","feColorMatrix","feComponentTransfer","feComposite","feConvolveMatrix","feDiffuseLighting","feDisplacementMap","feFlood","feGaussianBlur","feImage","feMerge","feMorphology","feOffset","feSpecularLighting","feTile","feTurbulence","linearGradient","radialGradient","stop","circle","ellipse","image","line","path","polygon","polyline","rect","text","use","textPath","tspan","foreignObject","clipPath"],s=(l,p,{lineComments:h=!1,selectorInterpolation:b}={})=>{let _=l.regex,v=h?[l.C_BLOCK_COMMENT_MODE,l.C_LINE_COMMENT_MODE]:[l.C_BLOCK_COMMENT_MODE],w=n("[a-zA-Z_-]","[a-zA-Z0-9_-]"),u=n("[a-zA-Z0-9_-]","[a-zA-Z0-9_-]"),f={begin:/\(/,end:/\)/,contains:[...v,p.ATTRIBUTE_SELECTOR_MODE,...b?[b]:[],{match:_.concat(/\./,w),scope:"selector-class"},{match:_.concat(/#/,u),scope:"selector-id"},{match:_.concat(/::?/,"(?:"+m.join("|")+")",/(?![\w-])/),scope:"selector-pseudo"},"self"]};return{begin:/@scope(?!\s*(?::|\[|\(\s*\)))(?=[\s({]|\/\*|$)/,beginScope:"keyword",end:/(?=[{};])/,keywords:{$pattern:/[a-z-]+/,keyword:"to"},contains:[...v,f]}},a=["any-hover","any-pointer","aspect-ratio","color","color-gamut","color-index","device-aspect-ratio","device-height","device-width","display-mode","dynamic-range","forced-colors","grid","height","hover","inverted-colors","monochrome","orientation","overflow-block","overflow-inline","pointer","prefers-color-scheme","prefers-contrast","prefers-reduced-data","prefers-reduced-motion","prefers-reduced-transparency","resolution","scan","scripting","update","video-dynamic-range","width","min-width","max-width","min-height","max-height"].sort().reverse(),c=["active","any-link","blank","checked","current","default","defined","dir","disabled","drop","empty","enabled","first","first-child","first-of-type","fullscreen","future","focus","focus-visible","focus-within","has","host","host-context","hover","indeterminate","in-range","invalid","is","lang","last-child","last-of-type","left","link","local-link","not","nth-child","nth-col","nth-last-child","nth-last-col","nth-last-of-type","nth-of-type","only-child","only-of-type","optional","out-of-range","past","placeholder-shown","read-only","read-write","required","right","root","scope","target","target-within","user-invalid","valid","visited","where"].sort().reverse(),r=["checkmark","details-content","file-selector-button","picker","picker-icon","after","backdrop","before","cue","cue-region","first-letter","first-line","grammar-error","highlight","marker","part","placeholder","search-text","selection","slotted","spelling-error","target-text","view-transition","view-transition-group","view-transition-group-children","view-transition-image-pair","view-transition-old","view-transition-new"].sort().reverse(),g=["accent-color","align-content","align-items","align-self","alignment-baseline","all","anchor-name","anchor-scope","animation","animation-composition","animation-delay","animation-direction","animation-duration","animation-fill-mode","animation-iteration-count","animation-name","animation-play-state","animation-range","animation-range-end","animation-range-start","animation-timeline","animation-timing-function","appearance","aspect-ratio","backdrop-filter","backface-visibility","background","background-attachment","background-blend-mode","background-clip","background-color","background-image","background-origin","background-position","background-position-x","background-position-y","background-repeat","background-size","baseline-shift","block-size","border","border-block","border-block-color","border-block-end","border-block-end-color","border-block-end-style","border-block-end-width","border-block-start","border-block-start-color","border-block-start-style","border-block-start-width","border-block-style","border-block-width","border-bottom","border-bottom-color","border-bottom-left-radius","border-bottom-right-radius","border-bottom-style","border-bottom-width","border-collapse","border-color","border-end-end-radius","border-end-start-radius","border-image","border-image-outset","border-image-repeat","border-image-slice","border-image-source","border-image-width","border-inline","border-inline-color","border-inline-end","border-inline-end-color","border-inline-end-style","border-inline-end-width","border-inline-start","border-inline-start-color","border-inline-start-style","border-inline-start-width","border-inline-style","border-inline-width","border-left","border-left-color","border-left-style","border-left-width","border-radius","border-right","border-right-color","border-right-style","border-right-width","border-spacing","border-start-end-radius","border-start-start-radius","border-style","border-top","border-top-color","border-top-left-radius","border-top-right-radius","border-top-style","border-top-width","border-width","bottom","box-align","box-decoration-break","box-direction","box-flex","box-flex-group","box-lines","box-ordinal-group","box-orient","box-pack","box-shadow","box-sizing","break-after","break-before","break-inside","caption-side","caret-color","clear","clip","clip-path","clip-rule","color","color-interpolation","color-interpolation-filters","color-profile","color-rendering","color-scheme","column-count","column-fill","column-gap","column-rule","column-rule-color","column-rule-style","column-rule-width","column-span","column-width","columns","contain","contain-intrinsic-block-size","contain-intrinsic-height","contain-intrinsic-inline-size","contain-intrinsic-size","contain-intrinsic-width","container","container-name","container-type","content","content-visibility","corner-bottom-left-shape","corner-bottom-right-shape","corner-shape","corner-top-left-shape","corner-top-right-shape","counter-increment","counter-reset","counter-set","cue","cue-after","cue-before","cursor","cx","cy","direction","display","dominant-baseline","empty-cells","enable-background","field-sizing","fill","fill-opacity","fill-rule","filter","flex","flex-basis","flex-direction","flex-flow","flex-grow","flex-shrink","flex-wrap","float","flood-color","flood-opacity","flow","font","font-display","font-family","font-feature-settings","font-kerning","font-language-override","font-optical-sizing","font-palette","font-size","font-size-adjust","font-smooth","font-smoothing","font-stretch","font-style","font-synthesis","font-synthesis-position","font-synthesis-small-caps","font-synthesis-style","font-synthesis-weight","font-variant","font-variant-alternates","font-variant-caps","font-variant-east-asian","font-variant-emoji","font-variant-ligatures","font-variant-numeric","font-variant-position","font-variation-settings","font-weight","forced-color-adjust","gap","glyph-orientation-horizontal","glyph-orientation-vertical","grid","grid-area","grid-auto-columns","grid-auto-flow","grid-auto-rows","grid-column","grid-column-end","grid-column-start","grid-gap","grid-row","grid-row-end","grid-row-start","grid-template","grid-template-areas","grid-template-columns","grid-template-rows","hanging-punctuation","height","hyphenate-character","hyphenate-limit-chars","hyphens","icon","image-orientation","image-rendering","image-resolution","ime-mode","initial-letter","initial-letter-align","inline-size","inset","inset-area","inset-block","inset-block-end","inset-block-start","inset-inline","inset-inline-end","inset-inline-start","isolation","justify-content","justify-items","justify-self","kerning","left","letter-spacing","lighting-color","line-break","line-height","line-height-step","list-style","list-style-image","list-style-position","list-style-type","margin","margin-block","margin-block-end","margin-block-start","margin-bottom","margin-inline","margin-inline-end","margin-inline-start","margin-left","margin-right","margin-top","margin-trim","marker","marker-end","marker-mid","marker-start","marks","mask","mask-border","mask-border-mode","mask-border-outset","mask-border-repeat","mask-border-slice","mask-border-source","mask-border-width","mask-clip","mask-composite","mask-image","mask-mode","mask-origin","mask-position","mask-repeat","mask-size","mask-type","masonry-auto-flow","math-depth","math-shift","math-style","max-block-size","max-height","max-inline-size","max-width","min-block-size","min-height","min-inline-size","min-width","mix-blend-mode","nav-down","nav-index","nav-left","nav-right","nav-up","none","normal","object-fit","object-position","offset","offset-anchor","offset-distance","offset-path","offset-position","offset-rotate","opacity","order","orphans","outline","outline-color","outline-offset","outline-style","outline-width","overflow","overflow-anchor","overflow-block","overflow-clip-margin","overflow-inline","overflow-wrap","overflow-x","overflow-y","overlay","overscroll-behavior","overscroll-behavior-block","overscroll-behavior-inline","overscroll-behavior-x","overscroll-behavior-y","padding","padding-block","padding-block-end","padding-block-start","padding-bottom","padding-inline","padding-inline-end","padding-inline-start","padding-left","padding-right","padding-top","page","page-break-after","page-break-before","page-break-inside","paint-order","pause","pause-after","pause-before","perspective","perspective-origin","place-content","place-items","place-self","pointer-events","position","position-anchor","position-area","position-try","position-try-fallbacks","position-try-order","position-visibility","print-color-adjust","quotes","r","resize","rest","rest-after","rest-before","right","rotate","row-gap","ruby-align","ruby-position","scale","scroll-behavior","scroll-margin","scroll-margin-block","scroll-margin-block-end","scroll-margin-block-start","scroll-margin-bottom","scroll-margin-inline","scroll-margin-inline-end","scroll-margin-inline-start","scroll-margin-left","scroll-margin-right","scroll-margin-top","scroll-padding","scroll-padding-block","scroll-padding-block-end","scroll-padding-block-start","scroll-padding-bottom","scroll-padding-inline","scroll-padding-inline-end","scroll-padding-inline-start","scroll-padding-left","scroll-padding-right","scroll-padding-top","scroll-snap-align","scroll-snap-stop","scroll-snap-type","scroll-timeline","scroll-timeline-axis","scroll-timeline-name","scrollbar-color","scrollbar-gutter","scrollbar-width","shape-image-threshold","shape-margin","shape-outside","shape-rendering","speak","speak-as","src","stop-color","stop-opacity","stroke","stroke-dasharray","stroke-dashoffset","stroke-linecap","stroke-linejoin","stroke-miterlimit","stroke-opacity","stroke-width","tab-size","table-layout","text-align","text-align-all","text-align-last","text-anchor","text-combine-upright","text-decoration","text-decoration-color","text-decoration-line","text-decoration-skip","text-decoration-skip-ink","text-decoration-style","text-decoration-thickness","text-emphasis","text-emphasis-color","text-emphasis-position","text-emphasis-style","text-indent","text-justify","text-orientation","text-overflow","text-rendering","text-shadow","text-size-adjust","text-transform","text-underline-offset","text-underline-position","text-wrap","text-wrap-mode","text-wrap-style","timeline-scope","top","touch-action","transform","transform-box","transform-origin","transform-style","transition","transition-behavior","transition-delay","transition-duration","transition-property","transition-timing-function","translate","unicode-bidi","unicode-range","user-modify","user-select","vector-effect","vertical-align","view-timeline","view-timeline-axis","view-timeline-inset","view-timeline-name","view-transition-class","view-transition-group","view-transition-name","view-transition-scope","visibility","voice-balance","voice-duration","voice-family","voice-pitch","voice-range","voice-rate","voice-stress","voice-volume","white-space","white-space-collapse","widows","width","will-change","word-break","word-spacing","word-wrap","writing-mode","x","y","z-index","zoom"].sort().reverse(),o=["additive-symbols","fallback","negative","pad","prefix","range","speak-as","suffix","symbols","system"],d=(l,p,{lineComments:h=!1}={})=>{let b=l.regex,_=h?[l.C_BLOCK_COMMENT_MODE,l.C_LINE_COMMENT_MODE]:[l.C_BLOCK_COMMENT_MODE],v=/(?:[\t\n\f\r ]|\/\*(?:[^*]|\*(?!\/))*\*\/)/,w=n("[a-zA-Z_\\u0080-\\uffff-]","[a-zA-Z0-9_\\u0080-\\uffff-]"),u=[..._,l.QUOTE_STRING_MODE,l.APOS_STRING_MODE,p.CSS_NUMBER_MODE,p.FUNCTION_DISPATCH],f={begin:/\(/,end:/\)/,contains:[...u,"self"]};return{begin:b.concat(/@counter-style/,b.lookahead(b.concat(v,"+",w,v,"*",/\{/))),beginScope:"keyword",end:/\}/,contains:[..._,{begin:[/(?:^|[\s;{])/,b.either(...o),b.lookahead(b.concat(v,"*",/:/))],beginScope:{2:"attribute"},end:/(?=[;}])/,contains:[...u,f]}]}},m=c.concat(r).sort().reverse();return l=>{let p=(w=>{let u=w.regex;return{IMPORTANT:{scope:"meta",begin:"!important"},BLOCK_COMMENT:w.C_BLOCK_COMMENT_MODE,HEXCOLOR:{scope:"number",begin:/#(([0-9a-fA-F]{3,4})|(([0-9a-fA-F]{2}){3,4}))\b/},UNICODE_RANGE:{scope:"number",begin:/\b[Uu]\+[0-9A-Fa-f][0-9A-Fa-f?]{0,5}(-[0-9A-Fa-f][0-9A-Fa-f]{0,5})?/},FUNCTION_DISPATCH:{className:"built_in",begin:/[\w-]+(?=\()/},URL_FUNCTION:{begin:[/\b(?:url|data-uri)\b/,/\(/],beginScope:{1:"built_in"},end:/\)|\n/,endsWithParent:!0,contains:[w.APOS_STRING_MODE,w.QUOTE_STRING_MODE,{scope:"string",begin:/[^)\s,''"{}]/,end:/(?=[)\s''"{}])/}]},ATTRIBUTE_SELECTOR_MODE:{scope:"selector-attr",begin:/\[/,end:/\]/,illegal:"$",contains:[w.APOS_STRING_MODE,w.QUOTE_STRING_MODE]},CSS_NUMBER_MODE:{scope:"number",begin:u.concat(w.NUMBER_RE,u.optional(u.either(...t)))},CSS_IDENTIFIER:{match:/[a-zA-Z_][a-zA-Z0-9_-]*|--[0-9][a-zA-Z0-9_-]*/,relevance:0},CSS_VARIABLE:{scope:"attr",match:/--[A-Za-z0-9_-]+/},KEYFRAME_POSITION:{match:[/(?:^|[\s,{}])/,/(?:from|to)(?=\s*(?:\/\*|\/\/|[{,]|$))/],scope:{2:"selector-tag"}}}})(l),h=r,b=c,_="@[a-z-]+",v={className:"variable",begin:"(\\$[a-zA-Z-][a-zA-Z0-9_-]*)\\b",relevance:0};return{name:"SCSS",case_insensitive:!0,illegal:"[=/|'']",contains:[l.C_LINE_COMMENT_MODE,l.C_BLOCK_COMMENT_MODE,d(l,p,{lineComments:!0}),p.CSS_NUMBER_MODE,{className:"selector-id",begin:"#"+n("[A-Za-z0-9_-]","[A-Za-z0-9_-]"),relevance:0},{className:"selector-class",begin:"\\."+n("[A-Za-z0-9_-]","[A-Za-z0-9_-]"),relevance:0},p.ATTRIBUTE_SELECTOR_MODE,{className:"selector-tag",begin:"\\b("+i.join("|")+")\\b",relevance:0},p.KEYFRAME_POSITION,{className:"selector-pseudo",begin:":("+b.join("|")+")"},{className:"selector-pseudo",begin:":(:)?("+h.join("|")+")"},v,{begin:/\(/,end:/\)/,contains:[p.CSS_NUMBER_MODE]},p.CSS_VARIABLE,{className:"attribute",begin:"\\b("+g.join("|")+")\\b"},{begin:"\\b(whitespace|wait|w-resize|visible|vertical-text|vertical-ideographic|uppercase|upper-roman|upper-alpha|underline|transparent|top|thin|thick|text|text-top|text-bottom|tb-rl|table-header-group|table-footer-group|sw-resize|super|strict|static|square|solid|small-caps|separate|se-resize|scroll|s-resize|rtl|row-resize|ridge|right|repeat|repeat-y|repeat-x|relative|progress|pointer|overline|outside|outset|oblique|nowrap|not-allowed|normal|none|nw-resize|no-repeat|no-drop|newspaper|ne-resize|n-resize|move|middle|medium|ltr|lr-tb|lowercase|lower-roman|lower-alpha|loose|list-item|line|line-through|line-edge|lighter|left|keep-all|justify|italic|inter-word|inter-ideograph|inside|inset|inline|inline-block|inherit|inactive|ideograph-space|ideograph-parenthesis|ideograph-numeric|ideograph-alpha|horizontal|hidden|help|hand|groove|fixed|ellipsis|e-resize|double|dotted|distribute|distribute-space|distribute-letter|distribute-all-lines|disc|disabled|default|decimal|dashed|crosshair|collapse|col-resize|circle|char|center|capitalize|break-word|break-all|bottom|both|bolder|bold|block|bidi-override|below|baseline|auto|always|all-scroll|absolute|table|table-cell)\\b"},{begin:/:/,end:/[;}{]/,relevance:0,contains:[p.BLOCK_COMMENT,v,p.HEXCOLOR,p.CSS_NUMBER_MODE,p.UNICODE_RANGE,l.QUOTE_STRING_MODE,l.APOS_STRING_MODE,p.IMPORTANT,p.URL_FUNCTION,p.FUNCTION_DISPATCH,p.CSS_IDENTIFIER]},{begin:"@(page|font-face)",keywords:{$pattern:_,keyword:"@page @font-face"}},s(l,p,{lineComments:!0}),{begin:"@",end:"[{;]",returnBegin:!0,keywords:{$pattern:/[a-z-]+/,keyword:"and or not only",attribute:a.join(" ")},contains:[l.C_LINE_COMMENT_MODE,l.C_BLOCK_COMMENT_MODE,{begin:_,className:"keyword"},{match:/\bselector(?=\()/,scope:"built_in"},{begin:/[a-z-]+(?=:)/,className:"attribute"},v,l.QUOTE_STRING_MODE,l.APOS_STRING_MODE,p.HEXCOLOR,p.CSS_NUMBER_MODE]},p.FUNCTION_DISPATCH]}}})(),wn=$t;var Ft=(()=>{"use strict";return e=>{let n=/[a-zA-Z@][a-zA-Z0-9_]*/,t={$pattern:n,keyword:["@interface","@class","@protocol","@implementation"]};return{name:"Objective-C",aliases:["mm","objc","obj-c","obj-c++","objective-c++"],keywords:{"variable.language":["this","super"],$pattern:n,keyword:["while","export","sizeof","typedef","const","struct","for","union","volatile","static","mutable","if","do","return","goto","enum","else","break","extern","asm","case","default","register","explicit","typename","switch","continue","inline","readonly","assign","readwrite","self","@synchronized","id","typeof","nonatomic","IBOutlet","IBAction","strong","weak","copy","in","out","inout","bycopy","byref","oneway","__strong","__weak","__block","__autoreleasing","@private","@protected","@public","@try","@property","@end","@throw","@catch","@finally","@autoreleasepool","@synthesize","@dynamic","@selector","@optional","@required","@encode","@package","@import","@defs","@compatibility_alias","__bridge","__bridge_transfer","__bridge_retained","__bridge_retain","__covariant","__contravariant","__kindof","_Nonnull","_Nullable","_Null_unspecified","__FUNCTION__","__PRETTY_FUNCTION__","__attribute__","getter","setter","retain","unsafe_unretained","nonnull","nullable","null_unspecified","null_resettable","class","instancetype","NS_DESIGNATED_INITIALIZER","NS_UNAVAILABLE","NS_REQUIRES_SUPER","NS_RETURNS_INNER_POINTER","NS_INLINE","NS_AVAILABLE","NS_DEPRECATED","NS_ENUM","NS_OPTIONS","NS_SWIFT_UNAVAILABLE","NS_ASSUME_NONNULL_BEGIN","NS_ASSUME_NONNULL_END","NS_REFINED_FOR_SWIFT","NS_SWIFT_NAME","NS_SWIFT_NOTHROW","NS_DURING","NS_HANDLER","NS_ENDHANDLER","NS_VALUERETURN","NS_VOIDRETURN"],literal:["false","true","FALSE","TRUE","nil","YES","NO","NULL"],built_in:["dispatch_once_t","dispatch_queue_t","dispatch_sync","dispatch_async","dispatch_once"],type:["int","float","char","unsigned","signed","short","long","double","wchar_t","unichar","void","bool","BOOL","id|0","_Bool"]},illegal:"</",contains:[{className:"built_in",begin:"\\b(AV|CA|CF|CG|CI|CL|CM|CN|CT|MK|MP|MTK|MTL|NS|SCN|SK|UI|WK|XC)\\w+"},e.C_LINE_COMMENT_MODE,e.C_BLOCK_COMMENT_MODE,e.C_NUMBER_MODE,e.QUOTE_STRING_MODE,e.APOS_STRING_MODE,{className:"string",variants:[{begin:''@"'',end:''"'',illegal:"\\n",contains:[e.BACKSLASH_ESCAPE]}]},{className:"meta",begin:/#\s*[a-z]+\b/,end:/$/,keywords:{keyword:"if else elif endif define undef warning error line pragma ifdef ifndef include"},contains:[{begin:/\\\n/,relevance:0},e.inherit(e.QUOTE_STRING_MODE,{className:"string"}),{className:"string",begin:/<.*?>/,end:/$/,illegal:"\\n"},e.C_LINE_COMMENT_MODE,e.C_BLOCK_COMMENT_MODE]},{className:"class",begin:"("+t.keyword.join("|")+")\\b",end:/(\{|$)/,excludeEnd:!0,keywords:t,contains:[e.UNDERSCORE_TITLE_MODE]},{begin:"\\."+e.UNDERSCORE_IDENT_RE,relevance:0}]}}})(),Nn=Ft;var jt=(()=>{"use strict";return e=>{let n=e.regex,t=/[A-Za-z_$][A-Za-z0-9_$]*/,i={className:"subst",variants:[{begin:"\\$[A-Za-z0-9_]+"}]},s={className:"subst",variants:[{begin:/\$\{/,end:/\}/}],keywords:"true false null this is new super"},a={className:"number",relevance:0,variants:[{match:/\b[0-9][0-9_]*(\.[0-9][0-9_]*)?([eE][+-]?[0-9][0-9_]*)?\b/},{match:/\b0[xX][0-9A-Fa-f][0-9A-Fa-f_]*\b/}]},c={className:"string",variants:[{begin:"r''''''",end:"''''''"},{begin:''r"""'',end:''"""''},{begin:"r''",end:"''",illegal:"\\n"},{begin:''r"'',end:''"'',illegal:"\\n"},{begin:"''''''",end:"''''''",contains:[e.BACKSLASH_ESCAPE,i,s]},{begin:''"""'',end:''"""'',contains:[e.BACKSLASH_ESCAPE,i,s]},{begin:"''",end:"''",illegal:"\\n",contains:[e.BACKSLASH_ESCAPE,i,s]},{begin:''"'',end:''"'',illegal:"\\n",contains:[e.BACKSLASH_ESCAPE,i,s]}]};s.contains=[a,c];let r=["Comparable","DateTime","Duration","Function","Iterable","Iterator","List","Map","Match","Object","Pattern","RegExp","Set","Stopwatch","String","StringBuffer","StringSink","Symbol","Type","Uri","bool","double","int","num","Element","ElementList"],g=r.map(m=>m+"?"),o={keyword:["abstract","as","assert","async","await","base","break","case","catch","class","const","continue","covariant","default","deferred","do","dynamic","else","enum","export","extends","extension","external","factory","false","final","finally","for","Function","get","hide","if","implements","import","in","interface","is","late","library","mixin","new","null","on","operator","part","required","rethrow","return","sealed","set","show","static","super","switch","sync","this","throw","true","try","typedef","var","void","when","while","with","yield"],built_in:r.concat(g).concat(["Never","Null","dynamic","print","document","querySelector","querySelectorAll","window"]),$pattern:/[A-Za-z][A-Za-z0-9_]*\??/},d={match:n.concat(/\b_?/,/(?:[A-Z]+[a-z0-9]+)+/,n.optional(/[A-Z]+/),/(?![A-Za-z0-9_])/),scope:"title.class"};return{name:"Dart",keywords:o,contains:[c,e.COMMENT(/\/\*\*(?!\/)/,/\*\//,{subLanguage:"markdown",relevance:0}),e.COMMENT(/\/{3,} ?/,/$/,{contains:[{subLanguage:"markdown",begin:".",end:"$",relevance:0}]}),e.C_LINE_COMMENT_MODE,e.C_BLOCK_COMMENT_MODE,{className:"class",beginKeywords:"class interface",end:/\{/,excludeEnd:!0,contains:[{beginKeywords:"extends implements"},e.UNDERSCORE_TITLE_MODE]},d,{match:/\b(?!(?:assert|catch|for|if|switch|while)\b)[a-z_][A-Za-z0-9_]*(?=\()/,scope:"title.function"},a,{scope:"meta",match:n.concat(/@/,t,n.concat("(?:\\.",t,"){0,2}"))}]}}})(),xn=jt;var Pt=(()=>{"use strict";return e=>{let n=e.regex,t={className:"subst",variants:[{begin:"\\$[A-Za-z0-9_]+"},{begin:/\$\{/,end:/\}/}]},i={className:"string",variants:[{begin:''"""'',end:''"""''},{begin:''"'',end:''"'',illegal:"\\n",contains:[e.BACKSLASH_ESCAPE]},{begin:''[a-z]+"'',end:''"'',illegal:"\\n",contains:[e.BACKSLASH_ESCAPE,t]},{className:"string",begin:''[a-z]+"""'',end:''"""'',contains:[t],relevance:10}]},s={className:"type",begin:"\\b[A-Z][A-Za-z0-9_]*",relevance:0},a={className:"title",begin:/[^0-9\n\t "''(),.`{}\[\]:;][^\n\t "''(),.`{}\[\]:;]+|[^0-9\n\t "''(),.`{}\[\]:;=]/,relevance:0},c={className:"class",beginKeywords:"class object trait type",end:/[:={\[\n;]/,excludeEnd:!0,contains:[e.C_LINE_COMMENT_MODE,e.C_BLOCK_COMMENT_MODE,{beginKeywords:"extends with",relevance:10},{begin:/\[/,end:/\]/,excludeBegin:!0,excludeEnd:!0,relevance:0,contains:[s,e.C_LINE_COMMENT_MODE,e.C_BLOCK_COMMENT_MODE]},{className:"params",begin:/\(/,end:/\)/,excludeBegin:!0,excludeEnd:!0,relevance:0,contains:[s,e.C_LINE_COMMENT_MODE,e.C_BLOCK_COMMENT_MODE]},a]},r={className:"function",beginKeywords:"def",end:n.lookahead(/[:={\[(\n;]/),contains:[a]};return{name:"Scala",keywords:{literal:"true false null",keyword:"type yield lazy override def with val var sealed abstract private trait object if then forSome for while do throw finally protected extends import final return else break new catch super class case package default try this match continue throws implicit export enum given transparent"},contains:[{begin:["//>",/\s+/,/using/,/\s+/,/\S+/],beginScope:{1:"comment",3:"keyword",5:"type"},end:/$/,contains:[{className:"string",begin:/\S+/}]},e.C_LINE_COMMENT_MODE,e.C_BLOCK_COMMENT_MODE,i,s,r,c,e.C_NUMBER_MODE,{begin:[/^\s*/,"extension",/\s+(?=[[(])/],beginScope:{2:"keyword"}},{begin:[/^\s*/,/end/,/\s+/,/(extension\b)?/],beginScope:{2:"keyword",4:"keyword"}},{match:/\.inline\b/},{begin:/\binline(?=\s)/,keywords:"inline"},{begin:[/\(\s*/,/using/,/\s+(?!\))/],beginScope:{2:"keyword"}},{className:"meta",begin:"@[A-Za-z]+"}]}}})(),kn=Pt;var Ut=(()=>{"use strict";var e="[0-9](_*[0-9])*",n=`\\.(${e})`,t="[0-9a-fA-F](_*[0-9a-fA-F])*",i={className:"number",variants:[{begin:`(\\b(${e})((${n})|\\.)?|(${n}))[eE][+-]?(${e})[fFdD]?\\b`},{begin:`\\b(${e})((${n})[fFdD]?\\b|\\.([fFdD]\\b)?)`},{begin:`(${n})[fFdD]?\\b`},{begin:`\\b(${e})[fFdD]\\b`},{begin:`\\b0[xX]((${t})\\.?|(${t})?\\.(${t}))[pP][+-]?(${e})[fFdD]?\\b`},{begin:"\\b(0|[1-9](_*[0-9])*)[lL]?\\b"},{begin:`\\b0[xX](${t})[lL]?\\b`},{begin:"\\b0(_*[0-7])*[lL]?\\b"},{begin:"\\b0[bB][01](_*[01])*[lL]?\\b"}],relevance:0};function s(a,c={}){return c.variants=a,c}return a=>{let c=a.regex,r="[A-Za-z0-9_$]+",g=s([a.C_LINE_COMMENT_MODE,a.C_BLOCK_COMMENT_MODE,a.COMMENT("/\\*\\*","\\*/",{relevance:0,contains:[{begin:/\w+@/,relevance:0},{className:"doctag",begin:"@[A-Za-z]+"}]})]),o={className:"regexp",begin:/~?\/[^\/\n]+\//,contains:[a.BACKSLASH_ESCAPE]},d=i,m=s([{begin:/"""/,end:/"""/},{begin:/''''''/,end:/''''''/},{begin:"\\$/",end:"/\\$",relevance:10},a.APOS_STRING_MODE,a.QUOTE_STRING_MODE],{className:"string"}),l={match:[/(class|interface|trait|enum|record|extends|implements)/,/\s+/,a.UNDERSCORE_IDENT_RE],scope:{1:"keyword",3:"title.class"}};return{name:"Groovy",keywords:{"variable.language":"this super",literal:"true false null",type:["byte","short","char","int","long","boolean","float","double","void"],keyword:["def","as","in","assert","trait","abstract","static","volatile","transient","public","private","protected","synchronized","final","class","interface","enum","if","else","for","while","switch","case","break","default","continue","throw","throws","try","catch","finally","implements","extends","new","import","package","return","instanceof","var"]},contains:[a.SHEBANG({binary:"groovy",relevance:10}),g,m,o,d,l,{className:"meta",begin:"@[A-Za-z]+",relevance:0},{className:"attr",begin:r+"[ 	]*:",relevance:0},{begin:/\?/,end:/:/,relevance:0,contains:[g,m,o,d,"self"]},{className:"symbol",begin:"^[ 	]*"+c.lookahead(r+":"),excludeBegin:!0,end:r+":",relevance:0}],illegal:/#|<\//}}})(),On=Ut;var Gt=(()=>{"use strict";return e=>{let n=e.regex,t=/(?:(?:[a-zA-Z]|\.[._a-zA-Z])[._a-zA-Z0-9]*)|\.(?!\d)/,i=n.either(/0[xX][0-9a-fA-F]+\.[0-9a-fA-F]*[pP][+-]?\d+i?/,/0[xX][0-9a-fA-F]+(?:[pP][+-]?\d+)?[Li]?/,/(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?[Li]?/),s=/[=!<>:]=|\|\||&&|:::?|<-|<<-|->>|->|\|>|[-+*\/?!$&|:<=>@^~]|\*\*/,a=n.either(/[()]/,/[{}]/,/\[\[/,/[[\]]/,/\\/,/,/);return{name:"R",keywords:{$pattern:t,keyword:"function if in break next repeat else for while",literal:"NULL NA TRUE FALSE Inf NaN NA_integer_|10 NA_real_|10 NA_character_|10 NA_complex_|10",built_in:"LETTERS letters month.abb month.name pi T F abs acos acosh all any anyNA Arg as.call as.character as.complex as.double as.environment as.integer as.logical as.null.default as.numeric as.raw asin asinh atan atanh attr attributes baseenv browser c call ceiling class Conj cos cosh cospi cummax cummin cumprod cumsum digamma dim dimnames emptyenv exp expression floor forceAndCall gamma gc.time globalenv Im interactive invisible is.array is.atomic is.call is.character is.complex is.double is.environment is.expression is.finite is.function is.infinite is.integer is.language is.list is.logical is.matrix is.na is.name is.nan is.null is.numeric is.object is.pairlist is.raw is.recursive is.single is.symbol lazyLoadDBfetch length lgamma list log max min missing Mod names nargs nzchar oldClass on.exit pos.to.env proc.time prod quote range Re rep retracemem return round seq_along seq_len seq.int sign signif sin sinh sinpi sqrt standardGeneric substitute sum switch tan tanh tanpi tracemem trigamma trunc unclass untracemem UseMethod xtfrm"},contains:[e.COMMENT(/#''/,/$/,{contains:[{scope:"doctag",match:/@examples/,starts:{end:n.lookahead(n.either(/\n^#''\s*(?=@[a-zA-Z]+)/,/\n^(?!#'')/)),endsParent:!0}},{scope:"doctag",begin:"@param",end:/$/,contains:[{scope:"variable",variants:[{match:t},{match:/`(?:\\.|[^`\\]){1,1024}`/}],endsParent:!0}]},{scope:"doctag",match:/@[a-zA-Z]+/},{scope:"keyword",match:/\\[a-zA-Z]+/}]}),e.HASH_COMMENT_MODE,{scope:"string",contains:[e.BACKSLASH_ESCAPE],variants:[e.END_SAME_AS_BEGIN({begin:/[rR]"(-*)\(/,end:/\)(-*)"/}),e.END_SAME_AS_BEGIN({begin:/[rR]"(-*)\{/,end:/\}(-*)"/}),e.END_SAME_AS_BEGIN({begin:/[rR]"(-*)\[/,end:/\](-*)"/}),e.END_SAME_AS_BEGIN({begin:/[rR]''(-*)\(/,end:/\)(-*)''/}),e.END_SAME_AS_BEGIN({begin:/[rR]''(-*)\{/,end:/\}(-*)''/}),e.END_SAME_AS_BEGIN({begin:/[rR]''(-*)\[/,end:/\](-*)''/}),{begin:''"'',end:''"'',relevance:0},{begin:"''",end:"''",relevance:0}]},{relevance:0,variants:[{scope:{1:"operator",2:"number"},match:[s,i]},{scope:{1:"operator",2:"number"},match:[/%[^%]*%/,i]},{scope:{1:"punctuation",2:"number"},match:[a,i]},{scope:{2:"number"},match:[/[^a-zA-Z0-9._]|^/,i]}]},{scope:{3:"operator"},match:[t,/\s+/,/<-/,/\s+/]},{scope:"operator",relevance:0,variants:[{match:s},{match:/%[^%]*%/}]},{scope:"punctuation",relevance:0,match:a},{begin:"`",end:"`",contains:[{begin:/\\./}]}]}}})(),Mn=Gt;var Zt=(()=>{"use strict";return e=>{let n=e.regex,t=/[dualxmsipngr]{0,12}/,i={$pattern:/[\w.]+/,keyword:"abs accept alarm and atan2 bind binmode bless break caller chdir chmod chomp chop chown chr chroot class close closedir connect continue cos crypt dbmclose dbmopen defined delete die do dump each else elsif endgrent endhostent endnetent endprotoent endpwent endservent eof eval exec exists exit exp fcntl field fileno flock for foreach fork format formline getc getgrent getgrgid getgrnam gethostbyaddr gethostbyname gethostent getlogin getnetbyaddr getnetbyname getnetent getpeername getpgrp getpriority getprotobyname getprotobynumber getprotoent getpwent getpwnam getpwuid getservbyname getservbyport getservent getsockname getsockopt given glob gmtime goto grep gt hex if index int ioctl join keys kill last lc lcfirst length link listen local localtime log lstat lt ma map method mkdir msgctl msgget msgrcv msgsnd my ne next no not oct open opendir or ord our pack package pipe pop pos print printf prototype push q|0 qq quotemeta qw qx rand read readdir readline readlink readpipe recv redo ref rename require reset return reverse rewinddir rindex rmdir say scalar seek seekdir select semctl semget semop send setgrent sethostent setnetent setpgrp setpriority setprotoent setpwent setservent setsockopt shift shmctl shmget shmread shmwrite shutdown sin sleep socket socketpair sort splice split sprintf sqrt srand stat state study sub substr symlink syscall sysopen sysread sysseek system syswrite tell telldir tie tied time times tr truncate uc ucfirst umask undef unless unlink unpack unshift untie until use utime values vec wait waitpid wantarray warn when while write x|0 xor y|0"},s={className:"subst",begin:"[$@]\\{",end:"\\}",keywords:i},a={begin:/->\{/,end:/\}/},c={scope:"attr",match:/\s:\s*\w+(\s*\(.*?\))?/},r={scope:"variable",variants:[{begin:/\$\d/},{begin:n.concat(/[$%@](?!")(\^\w\b|#\w+(::\w+)*|\{\w+\}|\w+(::\w*)*)/,"(?![A-Za-z])(?![@$%])")},{begin:/[$%@](?!")[^\s\w{=]|\$=/,relevance:0}],contains:[c]},g={className:"number",variants:[{match:/0?\.[0-9][0-9_]+\b/},{match:/\bv?(0|[1-9][0-9_]*(\.[0-9_]+)?|[1-9][0-9_]*)\b/},{match:/\b0[0-7][0-7_]*\b/},{match:/\b0x[0-9a-fA-F][0-9a-fA-F_]*\b/},{match:/\b0b[0-1][0-1_]*\b/}],relevance:0},o=[e.BACKSLASH_ESCAPE,s,r],d=[/!/,/\//,/\|/,/\?/,/''/,/"/,/#/],m=(h,b,_="\\1")=>{let v=_==="\\1"?_:n.concat(_,b);return n.concat(n.concat("(?:",h,")"),b,/(?:\\.|[^\\\/])*?/,v,/(?:\\.|[^\\\/])*?/,_,t)},l=(h,b,_)=>n.concat(n.concat("(?:",h,")"),b,/(?:\\.|[^\\\/])*?/,_,t),p=[r,e.HASH_COMMENT_MODE,e.COMMENT(/^=\w/,/=cut/,{endsWithParent:!0}),a,{className:"string",contains:o,variants:[{begin:"q[qwxr]?\\s*\\(",end:"\\)",relevance:5},{begin:"q[qwxr]?\\s*\\[",end:"\\]",relevance:5},{begin:"q[qwxr]?\\s*\\{",end:"\\}",relevance:5},{begin:"q[qwxr]?\\s*\\|",end:"\\|",relevance:5},{begin:"q[qwxr]?\\s*<",end:">",relevance:5},{begin:"qw\\s+q",end:"q",relevance:5},{begin:"''",end:"''",contains:[e.BACKSLASH_ESCAPE]},{begin:''"'',end:''"''},{begin:"`",end:"`",contains:[e.BACKSLASH_ESCAPE]},{begin:/\{\w+\}/,relevance:0},{begin:"-?\\b\\w+\\s*=>",relevance:0}]},g,{begin:"(\\/\\/|"+e.RE_STARTERS_RE+"|\\b(split|return|print|reverse|grep)\\b)\\s*",keywords:"split return print reverse grep",relevance:0,contains:[e.HASH_COMMENT_MODE,{className:"regexp",variants:[{begin:m("s|tr|y",n.either(...d,{capture:!0}))},{begin:m("s|tr|y","\\(","\\)")},{begin:m("s|tr|y","\\[","\\]")},{begin:m("s|tr|y","\\{","\\}")}],relevance:2},{className:"regexp",variants:[{begin:/(m|qr)\/\//,relevance:0},{begin:l("(?:m|qr)?",/\//,/\//)},{begin:l("m|qr",n.either(...d,{capture:!0}),/\1/)},{begin:l("m|qr",/\(/,/\)/)},{begin:l("m|qr",/\[/,/\]/)},{begin:l("m|qr",/\{/,/\}/)}]}]},{scope:"function",beginKeywords:"sub method",end:/(?:\([^()\n]*\))?[;{]/,excludeEnd:!0,relevance:5,contains:[e.TITLE_MODE,c]},{className:"class",beginKeywords:"class",end:"[;{]",excludeEnd:!0,relevance:5,contains:[e.TITLE_MODE,c,g]},{begin:"-\\w\\b",relevance:0},{begin:"^__DATA__$",end:"^__END__$",subLanguage:"mojolicious",contains:[{begin:"^@@.*",end:"$",className:"comment"}]}];return s.contains=p,a.contains=p,{name:"Perl",aliases:["pl","pm"],keywords:i,contains:p}}})(),An=Zt;var Kt=(()=>{"use strict";return e=>{let n=[{begin:/\^{6}[0-9a-f]{6}/},{begin:/\^{5}[0-9a-f]{5}/},{begin:/\^{4}[0-9a-f]{4}/},{begin:/\^{3}[0-9a-f]{3}/},{begin:/\^{2}[0-9a-f]{2}/},{begin:/\^{2}[\u0000-\u007f]/}],t=[{className:"keyword",begin:/\\/,relevance:0,contains:[{endsParent:!0,begin:e.regex.either(...["(?:NeedsTeXFormat|RequirePackage|GetIdInfo)","Provides(?:Expl)?(?:Package|Class|File)","(?:DeclareOption|ProcessOptions)","(?:documentclass|usepackage|input|include)","makeat(?:letter|other)","ExplSyntax(?:On|Off)","(?:new|renew|provide)?command","(?:re)newenvironment","(?:New|Renew|Provide|Declare)(?:Expandable)?DocumentCommand","(?:New|Renew|Provide|Declare)DocumentEnvironment","(?:(?:e|g|x)?def|let)","(?:begin|end)","(?:part|chapter|(?:sub){0,2}section|(?:sub)?paragraph)","caption","(?:label|(?:eq|page|name)?ref|(?:paren|foot|super)?cite)","(?:alpha|beta|[Gg]amma|[Dd]elta|(?:var)?epsilon|zeta|eta|[Tt]heta|vartheta)","(?:iota|(?:var)?kappa|[Ll]ambda|mu|nu|[Xx]i|[Pp]i|varpi|(?:var)rho)","(?:[Ss]igma|varsigma|tau|[Uu]psilon|[Pp]hi|varphi|chi|[Pp]si|[Oo]mega)","(?:frac|sum|prod|lim|infty|times|sqrt|leq|geq|left|right|middle|[bB]igg?)","(?:[lr]angle|q?quad|[lcvdi]?dots|d?dot|hat|tilde|bar)"].map(b=>b+"(?![a-zA-Z@:_])"))},{endsParent:!0,begin:RegExp(["(?:__)?[a-zA-Z]{2,}_[a-zA-Z](?:_?[a-zA-Z])+:[a-zA-Z]*","[lgc]__?[a-zA-Z](?:_?[a-zA-Z])*_[a-zA-Z]{2,}","[qs]__?[a-zA-Z](?:_?[a-zA-Z])+","use(?:_i)?:[a-zA-Z]*","(?:else|fi|or):","(?:if|cs|exp):w","(?:hbox|vbox):n","::[a-zA-Z]_unbraced","::[a-zA-Z:]"].map(b=>b+"(?![a-zA-Z:_])").join("|"))},{endsParent:!0,variants:n},{endsParent:!0,relevance:0,variants:[{begin:/[a-zA-Z@]+/},{begin:/[^a-zA-Z@]?/}]}]},{className:"params",relevance:0,begin:/#+\d?/},{variants:n},{className:"built_in",relevance:0,begin:/[$&^_]/},{className:"meta",begin:/% ?!(T[eE]X|tex|BIB|bib)/,end:"$",relevance:10},e.COMMENT("%","$",{relevance:0})],i={begin:/\{/,end:/\}/,relevance:0,contains:["self",...t]},s=e.inherit(i,{relevance:0,endsParent:!0,contains:[i,...t]}),a={begin:/\[/,end:/\]/,endsParent:!0,relevance:0,contains:[i,...t]},c={begin:/\s+/,relevance:0},r=[s],g=[a],o=(b,_)=>({contains:[c],starts:{relevance:0,contains:b,starts:_}}),d=(b,_)=>({begin:"\\\\"+b+"(?![a-zA-Z@:_])",keywords:{$pattern:/\\[a-zA-Z]+/,keyword:"\\"+b},relevance:0,contains:[c],starts:_}),m=(b,_)=>e.inherit({begin:"\\\\begin(?=[ 	]*(\\r?\\n[ 	]*)?\\{"+b+"\\})",keywords:{$pattern:/\\[a-zA-Z]+/,keyword:"\\begin"},relevance:0},o(r,_)),l=(b="string")=>e.END_SAME_AS_BEGIN({className:b,begin:/(.|\r?\n)/,end:/(.|\r?\n)/,excludeBegin:!0,excludeEnd:!0,endsParent:!0}),p=b=>({className:"string",end:"(?=\\\\end\\{"+b+"\\})"}),h=(b="string")=>({relevance:0,begin:/\{/,starts:{endsParent:!0,contains:[{className:b,end:/(?=\})/,endsParent:!0,contains:[{begin:/\{/,end:/\}/,relevance:0,contains:["self"]}]}]}});return{name:"LaTeX",aliases:["tex"],contains:[...["verb","lstinline"].map(b=>d(b,{contains:[l()]})),d("mint",o(r,{contains:[l()]})),d("mintinline",o(r,{contains:[h(),l()]})),d("url",{contains:[h("link"),h("link")]}),d("hyperref",{contains:[h("link")]}),d("href",o(g,{contains:[h("link")]})),...[].concat(...["","\\*"].map(b=>[m("verbatim"+b,p("verbatim"+b)),m("filecontents"+b,o(r,p("filecontents"+b))),...["","B","L"].map(_=>m(_+"Verbatim"+b,o(g,p(_+"Verbatim"+b))))])),m("minted",o(g,o(r,p("minted")))),...t]}}})(),Sn=Kt;var qt=(()=>{"use strict";return e=>({name:"Plain text",aliases:["text","txt"],disableAutodetect:!0})})(),Cn=qt;S.registerLanguage("xml",He);S.registerLanguage("css",We);S.registerLanguage("javascript",Xe);S.registerLanguage("typescript",Qe);S.registerLanguage("json",Ve);S.registerLanguage("markdown",Je);S.registerLanguage("rust",Ye);S.registerLanguage("smalltalk",en);S.registerLanguage("python",nn);S.registerLanguage("java",tn);S.registerLanguage("go",an);S.registerLanguage("c",rn);S.registerLanguage("cpp",sn);S.registerLanguage("csharp",on);S.registerLanguage("bash",cn);S.registerLanguage("powershell",ln);S.registerLanguage("sql",dn);S.registerLanguage("yaml",gn);S.registerLanguage("ini",un);S.registerLanguage("ruby",bn);S.registerLanguage("php",mn);S.registerLanguage("swift",pn);S.registerLanguage("kotlin",hn);S.registerLanguage("lua",fn);S.registerLanguage("dockerfile",_n);S.registerLanguage("makefile",En);S.registerLanguage("diff",vn);S.registerLanguage("graphql",yn);S.registerLanguage("scss",wn);S.registerLanguage("objectivec",Nn);S.registerLanguage("dart",xn);S.registerLanguage("scala",kn);S.registerLanguage("groovy",On);S.registerLanguage("r",Mn);S.registerLanguage("perl",An);S.registerLanguage("latex",Sn);S.registerLanguage("plaintext",Cn);var Ht=S;return Zn(Wt);})();

    projectHighlighter=ProjectSyntax.default;
  }
  return projectHighlighter;
}
function fileLanguage(name){
  const lower=name.toLowerCase();
  if(/^dockerfile(?:\.|$)/.test(lower))return "dockerfile";
  if(lower==="makefile")return "makefile";
  if(!lower.includes("."))return "";
  const ext=lower.split(".").pop();
  const aliases=new Map([
    ["st","smalltalk"],["md","markdown"],["mdown","markdown"],["mdx","markdown"],
    ["js","javascript"],["mjs","javascript"],["cjs","javascript"],["jsx","javascript"],
    ["ts","typescript"],["mts","typescript"],["cts","typescript"],["tsx","typescript"],
    ["rs","rust"],["py","python"],["pyw","python"],["rb","ruby"],["cs","csharp"],
    ["h","c"],["cc","cpp"],["hpp","cpp"],["sh","bash"],["zsh","bash"],["ps1","powershell"],
    ["html","xml"],["htm","xml"],["svg","xml"],["vue","xml"],["svelte","xml"],
    ["yml","yaml"],["toml","ini"],["kt","kotlin"],["kts","kotlin"],["jsonc","json"],
    ["patch","diff"],["m","objectivec"],["pl","perl"],["tex","latex"]
  ]);
  return aliases.get(ext)||ext;
}
function colorSource(code,source,language){
  code.textContent=source;
  if(!language||source.length>131072||!source)return;
  try{
    const engine=syntaxEngine();
    if(!engine.getLanguage(language))return;
    const value=engine.highlight(source,{language,ignoreIllegals:true}).value;
    // Accept only the library''s token classes, never a URL, event handler
    // or arbitrary tag. On any mismatch preserve the exact source.
    if(value.replace(/<span class="[\w -]+">|<\/span>/g,"").includes("<"))return;
    const template=document.createElement("template");
    template.innerHTML=value;
    if(template.content.textContent!==source)return;
    code.replaceChildren(template.content);
  }catch{/* Keep the plain source if the lexer fails. */}
}
function createFileViewer(request){
  const dialog=el("file-viewer"),body=el("file-body"),title=el("file-name");
  const folder=el("file-location"),refresh=el("file-refresh");
  const modes=dialog.querySelector(".file-modes"),raw=el("file-raw"),rendered=el("file-rendered");
  const chat=room.querySelector(".conversation");
  if(!handset)chat.append(dialog);
  let file=null;
  const buttons=()=>picker.querySelectorAll("button[data-preview]");
  function mark(){
    for(const b of buttons()){
      if(b.dataset.preview===file?.key)b.setAttribute("aria-current","page");
      else b.removeAttribute("aria-current");
    }
  }
  function cover(active){
    room.classList.toggle("viewing-file",active);
    if(!handset)for(const node of chat.children)if(node!==dialog)node.inert=active;
    mark();
  }
  function valid(item){
    const group=find(item.owner)?.group;
    return canWrite&&group?.projectBinding===item.binding&&group?.projects?.some(p=>p.id===item.project);
  }
  function close(focus=false){
    if(!file)return;
    const {key,controller}=file;
    file=null;controller?.abort();
    dialog.close();cover(false);
    body.replaceChildren();title.textContent=title.title=folder.textContent=folder.title="";
    if(focus){
      if(!handset&&singleColumn())toggle(true);
      const origin=[...buttons()].find(b=>b.dataset.preview===key);
      origin?.focus({preventScroll:true});
    }
  }
  function message(text,retry=false){
    const note=label("div","","file-message");
    note.setAttribute("role","status");
    if(!retry&&refresh.disabled)note.append(actionIcon("spinner","spinner"));
    note.append(label("p",text));
    if(retry){
      const button=label("button","重试");
      button.type="button";button.addEventListener("click",read);note.append(button);
    }
    body.replaceChildren(note);
  }
  function showSource(source){
    if(!file||typeof file.text!=="string")return;
    const {text,lines,language}=file;
    raw.setAttribute("aria-pressed",String(source));
    rendered.setAttribute("aria-pressed",String(!source));
    if(!text){message("空文件");return}
    if(!source&&language==="markdown"){
      const article=replyBody(text,[]);
      article.classList.add("file-markdown");
      let budget=131072;
      for(const code of article.querySelectorAll("pre code[data-language]")){
        const value=code.textContent;
        budget-=value.length;
        if(budget<0)break;
        colorSource(code,value,code.dataset.language);
      }
      body.replaceChildren(article);
    }else{
      const pre=label("pre","","file-source"),code=label("code","");
      const gutter=label("span",Array.from({length:lines},(_,i)=>i+1).join("\n"),"file-lines");
      gutter.setAttribute("aria-hidden","true");
      colorSource(code,text,language);
      pre.append(gutter,code);body.replaceChildren(pre);
    }
    body.scrollTo(0,0);
  }
  async function read(){
    if(!file||!valid(file)){close();return}
    const item=file;
    item.controller?.abort();
    const task=item.controller=new AbortController();
    modes.hidden=true;refresh.disabled=true;
    delete item.text;
    message("正在读取…");
    try{
      if(!find(item.owner).group.projectRead)throw Error("请将项目所在主机的代理升级到 v0.36.0 或更高版本后重试。");
      const {page}=await request(item,{op:"project-read",project:item.project,parts:item.parts},task);
      if(file!==item||task!==item.controller||!valid(item))return;
      if(typeof page?.data!=="string"||page.data.length>524288)throw Error("文件预览数据无效。");
      const name=item.parts.at(-1);
      if(page.kind==="png"&&page.data.startsWith("iVBORw0KGgo")){
        const image=new Image();
        image.alt=name;image.src="data:image/png;base64,"+page.data;
        image.addEventListener("error",()=>{
          if(file===item&&task===item.controller)message("图片无法显示。",true);
        });
        const frame=label("div","","file-image");frame.append(image);
        body.replaceChildren(frame);
      }else if(page.kind==="text"){
        const bytes=Uint8Array.from(atob(page.data),c=>c.charCodeAt(0));
        if(bytes.length>262144)throw Error("文本超过 256 KiB。");
        item.text=new TextDecoder("utf-8",{fatal:true}).decode(bytes).replace(/\r\n?/g,"\n");
        item.lines=item.text.split("\n").length;
        item.language=fileLanguage(name);
        modes.hidden=item.language!=="markdown"||!item.text;
        showSource(modes.hidden||item.source);
      }else throw Error("暂不支持预览此文件。");
    }catch(error){
      if(file===item&&task===item.controller){
        message(error.message||"文件读取失败。",true);
      }
    }finally{
      if(file===item&&task===item.controller)refresh.disabled=false;
    }
  }
  function open(group,project,parts,key){
    if(!canWrite||!group.projectBinding)return;
    const name=parts.at(-1);
    file?.controller?.abort();
    if(!handset){
      if(direct?.active())direct.leave();
      hostPage.close();closePanel();
      if(singleColumn())toggle(false);
      media.leave();
    }
    file={owner:hostId(group),binding:group.projectBinding,project:project.id,parts,key,source:false};
    folder.textContent=folder.title=[project.name,...parts.slice(0,-1)].join(" / ");
    title.textContent=name;
    title.title=folder.textContent+" / "+name;
    el("file-icon").replaceChildren(fileTypeIcon(name,"session-symbol"));
    cover(true);
    if(!dialog.open)handset?dialog.showModal():dialog.show();
    title.focus({preventScroll:true});
    read();
  }
  function reconcile(){if(file&&!valid(file))close()}
  for(const mode of [raw,rendered])mode.addEventListener("click",()=>{
    if(file){file.source=mode===raw;showSource(file.source)}
  });
  refresh.addEventListener("click",read);
  el("file-close").addEventListener("click",()=>close(true));
  el("file-back").addEventListener("click",()=>close(true));
  dialog.addEventListener("cancel",e=>{e.preventDefault();close(true)});
  dialog.addEventListener("close",()=>{if(!dialog.open)close()});
  return {open,close,reconcile,active:()=>file?.key};
}
// Filesystem requests use the machine binding. Project icons are metadata:
// use the outline binding and an icon version, even when the host is offline.
function createProjects(){
  const dialog=el("project-dialog"),form=el("project-form"),name=el("project-name"),path=el("project-path");
  const up=el("project-up"),go=el("project-go"),choices=el("project-choices"),save=el("project-save");
  const status=el("project-message"),icons=el("project-icons"),cancel=el("project-cancel");
  const grid=el("project-grid"),tabs=el("project-icon-groups"),more=el("project-more");
  const upload=el("project-upload"),file=el("project-file"),photo=el("project-photo");
  const quick=["code","book","layers","terminal","database","globe","palette","box"];
  const branches=new Map(),preview=createFileViewer(request);
  let edit=null;
  const failure={
    "preview-legacy":"请将项目所在主机的代理升级至 v0.36.0 或更高版本。",
    "file-size":"文件过大。文本上限 256 KiB，图片上限 8 MiB。",
    "file-unsupported":"暂不支持这种文件或编码。可预览 UTF-8 文本、PNG、JPEG 和 WebP 图片。",
    "host-offline":"主机离线，上线后可重试。","project-missing":"目录不存在，或已移到其他位置。",
    "project-denied":"目录不在允许范围内，或代理没有读取权限。","project-exists":"这台主机已有同名项目，请换个名称。",
    "project-timeout":"主机未及时响应，请重试。","project-full":"这台主机的项目数已达上限。",
    "invalid-appearance":"请检查名称和图标。",restricted:"当前设备无权浏览目录。",
    "stale-project":"项目图标已在别处更新，请重新打开。","stale-group":"项目列表已变化，请重新打开。",
    reconnected:"主机连接已变化，请重新选择。",busy:"主机繁忙，请稍后重试。"
  };
  const unavailable=g=>g?.ready||g?.sessions?.some(s=>s.online)
    ?"请将目标主机的代理升级至 v0.30.0 或更高版本。":failure["host-offline"];
  function selectIcon(key){
    edit.icon=key;edit.error="";
    el("project-preview").replaceChildren(sessionIcon(key));
    photo.setAttribute("aria-pressed",String(key===edit.photo));
    for(const radio of grid.querySelectorAll("input"))radio.checked=radio.value===key;
    validate();
  }
  function drawIcons(){
    const {expanded,category,icon}=edit;
    more.setAttribute("aria-expanded",String(expanded));
    more.querySelector("span").textContent=expanded?"收起":"更多图标";
    tabs.hidden=!expanded;
    for(const tab of tabs.children)tab.setAttribute("aria-pressed",String(tab.textContent===category));
    const keys=expanded?[...symbols.keys()].filter(k=>symbols.get(k).dataset.group===category):quick.slice();
    if(!expanded&&symbols.has(icon)&&!keys.includes(icon))keys[keys.length-1]=icon;
    grid.replaceChildren();
    for(const key of keys){
      const item=label("label",""),control=label("input","");
      control.type="radio";control.name="icon";control.value=key;control.checked=key===icon;
      item.title=symbols.get(key).dataset.title;
      control.setAttribute("aria-label",item.title);
      control.addEventListener("change",()=>selectIcon(key));
      item.append(control,sessionIcon(key));grid.append(item);
    }
  }
  for(const category of categories)tabs.append(button(category,()=>{
    edit.category=category;drawIcons();
  }));
  more.addEventListener("click",()=>{
    edit.expanded=!edit.expanded;
    if(edit.expanded)edit.category=symbols.get(edit.icon)?.dataset.group||edit.category;
    drawIcons();
  });
  function setPhoto(key){
    edit.photo=key;
    photo.hidden=!key;photo.replaceChildren();
    if(key)photo.append(sessionIcon(key));
    upload.querySelector("span").textContent=key?"更换图片":"上传图标";
  }
  photo.addEventListener("click",()=>selectIcon(edit.photo));
  upload.addEventListener("click",()=>file.click());
  file.addEventListener("change",async()=>{
    const draft=edit,image=file.files[0];
    file.value="";
    if(!draft||!image||draft.loading||draft.saving)return;
    draft.loading=true;draft.error="";validate();
    try{
      const key=await thumbnail(image);
      if(draft!==edit||!dialog.open)return;
      setPhoto(key);selectIcon(key);
    }catch(e){draft.error=e.message||"图片处理失败，请重试。"}
    finally{draft.loading=false;if(draft===edit)validate()}
  });
  async function request({owner,binding},packet,ac=new AbortController()){
    const timer=setTimeout(()=>ac.abort(),8000);
    try{
      const res=await sessionFetch({method:"POST",cache:"no-store",signal:ac.signal,
        headers:{"X-Rewire":"node-sessions","X-Rewire-View":"chat-controls-v1",
          "X-Rewire-Session":owner,"Content-Type":"application/json"},
        body:JSON.stringify({...packet,binding})});
      const data=await res.json();
      if(!res.ok||!data.ok){
        if(packet.op==="project-read"){
          if(data.reason==="project-missing")throw Error("文件不存在，可能已被移动或删除。");
          if(data.reason==="project-denied")throw Error("代理无法访问此文件。请检查读取权限、目录范围和链接。");
        }
        throw Error(failure[data.reason]||"请求失败，请重试。");
      }
      const group=find(owner)?.group;
      const current=packet.op==="project-icon"?group?.outline?.binding:group?.projectBinding;
      if(!canWrite||data.owner!==owner||data.binding!==binding||current!==binding)
        throw Error(failure.reconnected);
      return data;
    }catch(e){
      if(e.name==="AbortError"||e instanceof TypeError)throw Error("连接中断，请重试。");
      throw e;
    }finally{clearTimeout(timer)}
  }
  function validate(){
    if(!edit)return;
    const group=find(edit.owner)?.group,busy=edit.reading||edit.saving||edit.loading;
    const project=edit.project,live=project&&group?.projects?.find(p=>p.id===project.id);
    const stale=!canWrite||edit.binding!==(project?group?.outline?.binding:group?.projectBinding);
    const changed=project&&(!live||live.iconVersion!==project.iconVersion);
    const title=name.value.trim();
    const invalid=!project&&([...title].length>64||/[\x00-\x1f\x7f-\x9f\u2028-\u202e\u2066-\u2069]/u.test(title));
    const duplicate=!project&&group?.projects?.some(p=>p.name===title);
    status.textContent=stale?failure[project?"stale-group":"reconnected"]:changed&&!edit.saving?failure["stale-project"]:
      edit.error||(edit.loading?"正在处理图片…":invalid?"名称限 1–64 个单行字符。":
      duplicate?failure["project-exists"]:project?"":"浏览当前目录和子目录，仅显示名称和类型。");
    up.disabled=!!busy||stale||!edit.page?.path;
    go.disabled=!!busy||stale;
    path.disabled=!!project||!!busy||stale;
    name.disabled=!!project||!!edit.saving;
    icons.disabled=!!edit.loading||!!edit.saving||!!changed||stale;
    cancel.disabled=!!edit.saving;
    save.disabled=!!busy||stale||!!changed||invalid||!!duplicate||
      (project?edit.icon===project.icon:!title||!path.value.trim());
    save.textContent=project?(edit.saving?"正在保存…":"保存"):(edit.saving?"正在创建…":"创建项目");
  }
  function button(title,fn){
    const b=label("button",title);b.type="button";b.addEventListener("click",fn);return b;
  }
  function showChoices(){
    const page=edit.page;
    choices.replaceChildren();
    if(!page)return;
    for(const [entry] of page.items){
      const target=!page.path||page.path.endsWith(page.separator)?page.path+entry:page.path+page.separator+entry;
      const b=button("",()=>pick(target));
      b.title=target;
      b.append(sessionIcon("folder"),label("span",entry,"pick-name"),actionIcon("chevron-right"));
      choices.append(b);
    }
    if(!page.items.length)choices.append(label("p",page.path?"当前目录没有可选的子目录":"暂无可选目录"));
    if(page.next!=null)choices.append(button("加载更多目录",()=>pick(page.path,page.next)));
  }
  async function pick(value,offset=0){
    const draft=edit;
    if(!draft||draft.reading||draft.saving)return;
    draft.reading=true;draft.error="";
    const scroll=offset?choices.scrollTop:0;
    choices.replaceChildren(label("p","正在读取目录…"));validate();
    try{
      const {page}=await request(draft,{op:"project-pick",path:value,offset});
      if(edit!==draft)return;
      if(offset)page.items=draft.page.items.concat(page.items);
      draft.page=page;
      path.value=page.path;
      path.scrollLeft=path.scrollWidth;
    }catch(e){draft.error=e.message}
    finally{
      if(edit===draft){
        draft.reading=false;showChoices();choices.scrollTop=scroll;validate();
      }
    }
  }
  function open(owner,projectId){
    const group=find(owner)?.group;
    if(!canWrite||!group)return;
    const project=projectId&&group.projects?.find(p=>p.id===projectId);
    if(projectId&&(!project||!group.outline?.binding)){notice(failure["stale-group"]);return}
    if(!project&&!group.projectBinding){notice(unavailable(group));return}
    const icon=project?.icon||quick[0];
    edit={owner,project,binding:project?group.outline.binding:group.projectBinding,
      icon,expanded:!!project,category:symbols.get(icon)?.dataset.group||categories[0]};
    el("project-title").textContent=project?"更换项目图标":"新建项目";
    el("project-host").textContent=agentTitle(group);
    el("project-name-label").hidden=name.hidden=el("project-directory").hidden=!!project;
    el("project-current").hidden=!project;
    el("project-current").textContent=project?.name||"";
    name.value=path.value=file.value="";
    setPhoto(isPhoto(icon)?icon:null);drawIcons();selectIcon(icon);
    dialog.showModal();el("project-body").scrollTop=0;
    if(project||handset)el("project-title").focus({preventScroll:true});
    else name.focus();
    if(!project)pick("");
  }
  up.addEventListener("click",()=>pick(edit.page.parent));
  go.addEventListener("click",()=>pick(path.value));
  path.addEventListener("keydown",e=>{
    if(e.key==="Enter"&&!e.isComposing){e.preventDefault();pick(path.value)}
  });
  form.addEventListener("input",()=>{if(edit){edit.error="";validate()}});
  cancel.addEventListener("click",()=>dialog.close());
  onBackdrop(dialog,()=>{if(!edit?.saving)dialog.close()});
  dialog.addEventListener("cancel",e=>{if(edit?.saving)e.preventDefault()});
  dialog.addEventListener("close",()=>{
    if(dialog.open)return;
    edit=null;choices.replaceChildren();name.value=path.value=file.value="";
    photo.replaceChildren();el("project-preview").replaceChildren();
  });
  form.addEventListener("submit",async e=>{
    e.preventDefault();validate();
    if(!edit||save.disabled)return;
    const draft=edit;
    draft.saving=true;draft.error="";validate();
    try{
      if(draft.project){
        const {project}=await request(draft,{op:"project-icon",project:draft.project.id,
          iconVersion:draft.project.iconVersion??0,icon:draft.icon});
        if(edit!==draft)return;
        if(project?.id!==draft.project.id||project.icon!==draft.icon)throw Error(failure["stale-project"]);
        const group=find(draft.owner).group;
        group.projects=group.projects.map(p=>p.id===project.id&&(p.iconVersion??0)<=project.iconVersion?project:p);
        dialog.close();repaint();sync();
        return;
      }
      const {project}=await request(draft,{op:"project-create",path:path.value,
        name:name.value.trim(),icon:draft.icon});
      if(edit!==draft)return;
      const group=find(draft.owner).group;
      if(!group.projects.some(p=>p.id===project.id))group.projects.push(project);
      if(group.outline?.projectGroups&&!group.outline.folders.some(f=>f.id===project.id))
        group.outline.folders.push({id:project.id,name:project.name,parent:"",project:true});
      dialog.close();
      if(foldedHosts.has(draft.owner))setHostFold(draft.owner,false);
      expand(group,project,[]);
      sync();
      [...picker.querySelectorAll("[data-project]")].find(b=>b.dataset.project===project.id)?.scrollIntoView({block:"nearest"});
    }catch(e){draft.error=e.message}
    finally{draft.saving=false;validate()}
  });

  function reconcile(){
    preview.reconcile();
    for(const [key,state] of branches){
      const group=find(state.owner)?.group;
      if(!canWrite||state.binding!==group?.projectBinding||!group.projects?.some(p=>p.id===state.project))
        branches.delete(key);
    }
    if(!canWrite&&dialog.open)dialog.close();
    validate();
  }
  const keyFor=(project,parts)=>JSON.stringify([project.id,...parts]);
  function repaint(){signature="";drawPicker()}
  function fold(project,parts){
    for(const [key,state] of branches){
      if(state.project===project.id&&parts.every((v,i)=>v===state.parts[i]))branches.delete(key);
    }
  }
  async function expand(group,project,parts,offset=0){
    const owner=hostId(group),key=keyFor(project,parts);
    if(!group.projectBinding){notice(unavailable(group));return}
    const old=branches.get(key);
    if(!offset)fold(project,parts);
    const state={owner,binding:group.projectBinding,project:project.id,parts,loading:true,
      items:offset?old.items:[],next:offset||null};
    branches.set(key,state);repaint();
    try{
      const {page}=await request(state,{op:"project-list",project:project.id,parts,offset});
      state.items.push(...page.items);state.next=page.next;state.skipped=page.skipped;
    }catch(e){state.error=e.message}
    finally{state.loading=false;if(branches.get(key)===state)repaint()}
  }
  function files(group,project,container,level=1){
    function directory(parts,box){
      const key=keyFor(project,parts),state=branches.get(key),root=!parts.length;
      const title=root?(level?"项目文件":project.name):parts.at(-1);
      const row=label("div","","project-row"),toggle=button("",()=>{
        if(state){fold(project,parts);repaint()}
        else expand(group,project,parts);
      });
      row.style.setProperty("--level",level+parts.length);
      toggle.dataset.branch=key;
      branchTitle(toggle,!!state,root&&!level?project.icon:"folder",title);
      toggle.title=root?project.path:title;
      if(root){
        if(level){
          toggle.dataset.files=project.id;
          toggle.setAttribute("aria-label","项目文件（只读）");
          toggle.title="只读 · "+project.path;
        }else toggle.dataset.project=project.id;
        if(!group.projectBinding)toggle.append(label("small",group.ready?"需升级":"离线"));
      }
      row.append(toggle);box.append(row);
      if(!state)return;
      if(!state.loading){
        const reload=button("",()=>expand(group,project,parts));
        reload.className="project-refresh";reload.title="刷新目录";
        reload.setAttribute("aria-label","刷新 "+title);reload.append(actionIcon("reset"));row.append(reload);
      }
      const body=label("div","","project-children");
      body.style.setProperty("--level",level+parts.length+1);
      body.setAttribute("role","group");body.setAttribute("aria-label",title);box.append(body);
      for(const [name,kind] of state.items){
        if(kind==="dir"){directory([...parts,name],body);continue}
        const leaf=label(kind==="file"?"button":"div","","project-leaf");
        if(kind==="file"){
          const path=[...parts,name];
          leaf.type="button";leaf.dataset.preview=keyFor(project,path);
          leaf.setAttribute("aria-controls","file-viewer");
          if(handset)leaf.setAttribute("aria-haspopup","dialog");
          if(preview.active()===leaf.dataset.preview)leaf.setAttribute("aria-current","page");
          leaf.addEventListener("click",()=>preview.open(group,project,path,leaf.dataset.preview));
        }
        leaf.title=kind==="file"?name:name+" · 链接或特殊文件，无法展开";
        const glyph=kind==="file"?fileTypeIcon(name,"session-symbol"):sessionIcon("link");
        leaf.append(glyph,label("span",name,"pick-name"));
        body.append(leaf);
      }
      const info=state.loading?"正在读取…":state.error||(state.skipped?"部分条目无法显示":!state.items.length?"空目录":"");
      if(info)body.append(label("p",info,"project-info"));
      if(!state.loading&&(state.error||state.next)){
        const b=button(state.error?"重试":"加载更多",()=>expand(group,project,parts,state.next||0));
        b.className="project-more";body.append(b);
      }
    }
    directory([],container);
  }
  function draw(group,block){
    for(const project of group.projects||[]){
      const tree=label("div","","project-tree");
      block.append(tree);files(group,project,tree,0);
    }
  }
  return {open,draw,files,reconcile,preview};
}
const projects=createProjects();
const grouping=createSessionGroups();
const overview=!phone&&readAccount?createSessionOverview():null;
if(overview)mountSharedFiles();
// Fold the whole host, preserving all nested project and folder choices.
const foldedHosts=new Set(),hostFoldsKey="rewire.collapsedHosts.v1";
try{
  const ids=JSON.parse(localStorage.getItem(hostFoldsKey));
  if(Array.isArray(ids))for(const key of ids)if(typeof key==="string")foldedHosts.add(key);
}catch{}
function setHostFold(owner,folded){
  if(folded)foldedHosts.add(owner);else foldedHosts.delete(owner);
  try{localStorage.setItem(hostFoldsKey,JSON.stringify([...foldedHosts]))}catch{}
}
function hostDisclosure(block,owner,name){
  const button=label("button","","host-fold");
  button.type="button";button.dataset.foldHost=owner;
  button.append(actionIcon("chevron-down","host-chevron"));
  function update(){
    const folded=foldedHosts.has(owner);
    block.classList.toggle("host-folded",folded);
    button.setAttribute("aria-expanded",String(!folded));
    button.dataset.tip=(folded?"展开":"收起")+"主机 · "+name;
    button.setAttribute("aria-label",button.dataset.tip);
  }
  button.addEventListener("click",()=>{
    setHostFold(owner,!foldedHosts.has(owner));
    update();
  });
  update();
  return button;
}
function drawPicker(){
  // Preserve the native drag source across status-only poll responses.
  if(grouping.dragging())return;
  const stamp=JSON.stringify([groups,id,canWrite,inArchive,!!direct?.active(),overview?.update()]);
  if(stamp===signature)return;
  signature=stamp;
  projects.reconcile();
  const focused=document.activeElement?.dataset;
  // A different session can start or finish while the phone sheet is open.
  // Never carry a pending choice across a change to the selected row''s bindings.
  if(handset&&menuEntry){
    const {entry:next,group}=find(menuEntry.id)||{};
    if(!hasActions(next,group)||menuOutline!==group?.outline?.binding||next.pinBinding!==menuEntry.pinBinding||
        next.archiveBinding!==menuEntry.archiveBinding||next.name!==menuEntry.name)hideActions();
    else updateArchiveAction(next);
  }else hideActions();
  const top=picker.scrollTop,frag=document.createDocumentFragment();
  const count=groups.reduce((n,g)=>n+(g.archivedSessions?.length||0),0);
  archiveNavigation();
  archiveOpen.querySelector("span").textContent=archiveBack.querySelector("span").textContent=count?String(count):"";
  el("agent-count").textContent=(inArchive?count:groups.reduce((n,g)=>n+g.sessions.length,0))+" 个会话";
  if(!groups.length)frag.append(label("p","暂无会话。连接第一台电脑后会自动显示。","directory-note"));
  else if(inArchive&&!count)frag.append(label("p","暂无已归档的会话","directory-note"));
  for(const group of groups){
    // A legacy directory has no outline. Keep its pin-first order.
    const entries=inArchive?[...(group.archivedSessions||[])].sort((a,b)=>b.archivedAt-a.archivedAt)
      :phone&&!group.outline?[...group.sessions].sort((a,b)=>(b.pinOrder||0)-(a.pinOrder||0)):group.sessions;
    if(!entries.length)continue;
    const block=document.createElement("div"),by=document.createElement("div");
    block.className="agent-block";block.setAttribute("role","group");
    const tag=agentTag(group),name=agentTitle(group);
    block.setAttribute("aria-label","代理 "+name);
    by.className="node-label"+(group.ready?"":" wait");
    by.dataset.tip="代理 "+name;
    const owner=hostId(group);
    block.dataset.machine=owner;
    // Keep the menu accessible when folded. The archive heading remains a direct link.
    const fold=!inArchive&&owner?hostDisclosure(block,owner,name):null;
    const heading=fold||(owner?label("button","","host-link"):by);
    heading.append(actionIcon(group.local&&!phone?"monitor":"laptop"),label("span",group.agent,"node-name"));
    if(tag)heading.append(label("small",tag,fold&&group.local?"local-tag":""));
    if(fold){
      overview?.branch(fold,owner,"");
      by.append(fold,grouping.moreButton(group));
    }
    else if(owner){
      heading.type="button";heading.dataset.host=owner;
      heading.setAttribute("aria-label","查看主机状态 · "+name);
      heading.setAttribute("aria-controls","host-dialog");
      if(handset){
        heading.setAttribute("aria-haspopup","dialog");
        heading.append(actionIcon("chevron-right"));
      }
      by.append(heading);
    }

    block.append(by);
    // Shortcuts never take a row out of its shared group or affect its sort order.
    if(phone&&!inArchive&&group.outline){
      const pins=entries.filter(s=>s.pinOrder>0).sort((a,b)=>b.pinOrder-a.pinOrder);
      if(pins.length){
        const shortcuts=label("div","","phone-pins");
        shortcuts.setAttribute("role","group");shortcuts.setAttribute("aria-label","置顶会话");
        for(const item of pins){
          const link=label("button","");
          link.type="button";link.dataset.shortcut=item.id;
          link.append(svgIcon("session-icon-pin"),label("span",item.name,"pick-name"));
          link.setAttribute("aria-label","打开置顶会话 · "+item.name);
          shortcuts.append(link);
        }
        block.append(shortcuts);
      }
    }
    function sessionRow(item,container,depth=0){
      const button=document.createElement("button");
      button.type="button";button.className="session-item";button.dataset.session=item.id;
      if(depth)button.style.setProperty("--level",depth);
      if(grouping.canDrag(item,group))grouping.draggable(button);
      const pinned=phone&&!inArchive&&item.pinOrder>0;
      button.dataset.tip=name+" / "+item.name+(pinned?" · 已置顶":"");
      const status=[item.online===false?"离线":"",item.paused?"暂停":!item.waiting&&(item.busy||item.pending)?"忙":"",item.waiting?"排队 "+item.waiting:""].filter(Boolean).join(" · ");
      const hasDraft=item.id!==id&&!!(drafts.get(item.id)?.parts||drafts.get(item.id)?.value.trim());
      button.setAttribute("aria-label",button.dataset.tip+(hasDraft?"，有草稿":"")+"，"+(status||"空闲"));
      if(item.id===id&&!direct?.active())button.setAttribute("aria-current","true");
      button.append(sessionIcon(item.icon),label("span",item.name,"pick-name"));
      if(pinned)button.append(svgIcon("session-icon-pin","pin-mark"));
      if(hasDraft)button.append(label("small","草稿","draft-flag"));
      if(item.paused||!group.ready||item.online===false||item.waiting){
        const tag=item.paused?"暂停":!group.ready||item.online===false?"离线":"排队";
        button.append(label("small",tag+(item.waiting?" "+item.waiting:"")));
      }else if(!overview&&(item.busy||item.pending))button.append(actionIcon("spinner","spinner"));
      if(!inArchive)overview?.decorate(button,item.id);
      if(hasActions(item,group)){
        const row=label("div","","session-row"+(item.id===id&&!direct?.active()?" selected":""));
        const more=label("button","","session-more");
        more.type="button";more.dataset.actions=item.id;
        more.setAttribute("aria-label",item.name+" 的更多操作");
        more.setAttribute("aria-haspopup",handset?"dialog":"menu");
        more.setAttribute("aria-controls",handset?"session-actions":"archive-menu");
        more.setAttribute("aria-expanded",String(menuEntry?.id===item.id));
        more.dataset.tip="更多操作";
        row.append(button,more);container.append(row);
      }else container.append(button);
    }
    if(!inArchive&&group.outline)grouping.draw(group,block,sessionRow);
    else for(const item of entries)sessionRow(item,block);
    if(canWrite&&!inArchive&&!group.outline?.projectGroups)projects.draw(group,block);
    frag.append(block);
  }
  picker.replaceChildren(frag);picker.scrollTop=top;
  grouping.restoreMenu();
  const old=[...picker.querySelectorAll("button")].find(row=>focused?.actions?row.dataset.actions===focused.actions:focused?.session?row.dataset.session===focused.session:
    focused?.folder?row.dataset.folder===focused.folder:focused?.manage?row.dataset.manage===focused.manage:
    focused?.branch?row.dataset.branch===focused.branch:
    focused?.preview?row.dataset.preview===focused.preview:
    focused?.foldHost?row.dataset.foldHost===focused.foldHost:
    focused?.owner?row.dataset.owner===focused.owner:focused?.host&&row.dataset.host===focused.host);
  if(old)old.focus({preventScroll:true});
  if(pickerAction&&(groups.length||direct))positionList();
}
function positionList(){
  if(showChats){
    pickerAction=null;
    el("chats-tab").focus({preventScroll:true});return;
  }
  let item=direct?.focusTarget()||picker.querySelector(".group-head.has-current .group-toggle")||
    picker.querySelector("[aria-current]")||picker.querySelector("button[data-session]");
  item=picker.querySelector(".node-label [aria-current]")||item?.closest(".host-folded")?.querySelector(".host-fold")||
    item||direct?.section.querySelector("button");
  if(item&&item.offsetWidth){
    // After a tap, leave focus on the sheet title. WebKit can draw a keyboard ring on a focused row.
    if(pickerAction==="focus")item.focus({preventScroll:true});
    pickerAction=null;
    item.scrollIntoView({block:"nearest"});
  }
}
const rail=el("rail-width");
function toggle(open,event){
  overview?.close();
  hideActions();hideAppMenu();grouping.hideMenu();
  mobile?.close();closePanel();
  pickerAction=open?(handset&&event?.detail>0?"scroll":"focus"):null;
  if(handset){
    opener.setAttribute("aria-expanded",String(open));
    // Feedback and Undo must stay in the active modal''s focus scope.
    if(open){
      phonePicker.append(archiveNotice);
      phonePicker.showModal();
    }else if(phonePicker.open){
      phonePicker.close();
      room.append(archiveNotice);
    }
  }else{
    const full=narrow.matches;
    room.classList.toggle("choosing",open&&full);
    progress.update();
    if(open&&!full)room.classList.remove("collapsed");
    const visible=full?open:!room.classList.contains("collapsed");
    opener.setAttribute("aria-expanded",String(visible));
    const glyph=visible?"#rw-collapse-sidebar":"#rw-expand-sidebar";
    opener.querySelector("use").setAttribute("href",glyph);
    opener.dataset.tip=full?"切换会话":visible?"收起侧边栏":"展开侧边栏";
    opener.setAttribute("aria-label",opener.dataset.tip);
    layout();
  }
  if(open)positionList();
}
function toggleRail(event){
  if(singleColumn())toggle(opener.getAttribute("aria-expanded")!=="true",event);
  else{room.classList.toggle("collapsed");toggle(false)}
}
opener.addEventListener("click",toggleRail);
el("connect-help").addEventListener("click",event=>toggle(true,event));
function closePicker(){
  toggle(false);opener.focus({preventScroll:true});
}
el("picker-close").addEventListener("click",closePicker);
room.addEventListener("keydown",e=>{
  if(e.target.closest("#dm-dialog"))return;
  if(e.key==="Escape"&&!el("group-menu").hidden){e.preventDefault();grouping.hideMenu(true);return}
  if(e.key==="Escape"&&el("file-viewer").open&&!e.target.closest("dialog:not(#file-viewer)")){
    e.preventDefault();projects.preview.close(true);return;
  }
  if(document.querySelector(".picture-viewer[open]")||appearance.open||dialog.open||el("group-dialog").open||el("project-dialog").open||e.key!=="Escape")return;
  if(!appMenu.hidden){e.preventDefault();hideAppMenu(true);return}
  if(menuEntry){e.preventDefault();hideActions(true);return}
  if(inArchive&&!showChats&&e.target.closest("#picker,#phone-home,#phone-picker")){e.preventDefault();showArchive(false);return}
  if(handset&&el("host-dialog").open)return;
  if(phonePicker.open){e.preventDefault();closePicker();return}
  if(mobile?.isOpen()){e.preventDefault();mobile.close();return}
  if(!usagePanel.hidden||!modelPanel.hidden)closePanel(true);
  else if(room.classList.contains("choosing"))closePicker();
  else if(el("host-dialog").open){e.preventDefault();hostPage.close()}
  else if(!queue.hidden)collapseQueue();
  else progress.collapse();
});
function outside(e){
  if(!handset&&!e.target.closest(''#group-menu,[aria-controls="group-menu"]''))grouping.hideMenu();
  if(!e.target.closest("#app-menu,#app-more"))hideAppMenu();
  if(!handset&&!e.target.closest("#archive-menu,.session-more"))hideActions();
  if(mobile?.isOpen())return;
  if(!e.target.closest("#model,#usage,#model-panel,#usage-panel"))closePanel();
}
document.addEventListener("pointerdown",outside);
document.addEventListener("focusin",outside);
const widthKey="rewire.sidebar.width.v1";
let preferred=200,drag=null;
try{const w=Number(localStorage.getItem(widthKey));if(w>=168&&w<=480)preferred=w}catch{}
function layout(requested=preferred){
  const max=Math.max(168,Math.min(480,room.clientWidth-496));
  const value=Math.max(168,Math.min(max,Math.round(requested)));
  rail.setAttribute("aria-valuemax",String(max));
  rail.setAttribute("aria-valuenow",String(value));
  keepBottom(()=>{room.style.setProperty("--rail-width",value+"px");size();progress.fit()});
  placePanel();
  return value;
}
function storeWidth(value){
  preferred=layout(value);
  try{localStorage.setItem(widthKey,String(preferred))}catch{}
}
rail.addEventListener("pointerdown",e=>{
  if(e.button||!e.isPrimary)return;
  drag={pointer:e.pointerId,x:e.clientX,width:Number(rail.getAttribute("aria-valuenow"))};
  rail.setPointerCapture(e.pointerId);
  room.classList.add("resizing");
});
rail.addEventListener("pointermove",e=>{if(drag?.pointer===e.pointerId)layout(drag.width+e.clientX-drag.x)});
rail.addEventListener("pointerup",e=>{
  if(drag?.pointer===e.pointerId&&e.clientX!==drag.x)storeWidth(drag.width+e.clientX-drag.x);
});
rail.addEventListener("lostpointercapture",()=>{drag=null;room.classList.remove("resizing");layout()});
rail.addEventListener("dblclick",()=>storeWidth(200));
rail.addEventListener("keydown",e=>{
  const w=Number(rail.getAttribute("aria-valuenow"));
  const next={ArrowLeft:w-8,ArrowRight:w+8,Home:168,End:480,Enter:200}[e.key];
  if(next!==undefined){e.preventDefault();storeWidth(next)}
});
if(!handset)narrow.addEventListener("change",()=>toggle(false));
window.addEventListener("resize",()=>layout());
function choose(key,close=true,viaOverview=false){
  if(close)projects.preview.close();
  if(close)direct?.leave();
  if(!handset)hostPage.close();
  autoChoose=false;
  if(close){
    if(singleColumn())closePicker();else toggle(false);
  }
  if(!viaOverview){
    overview?.cancelJump();
    grouping.reveal(find(key)?.group,key);
  }
  if(id===key&&view){drawPicker();overview?.reveal();return}
  setChoice(key);
  target=find(id);
  drawPicker();
  heading(target?.entry.name||"对话","正在读取会话…");
  welcome("正在读取会话","");controls();
  sync();
}
picker.addEventListener("keydown",e=>{
  const more=e.target.closest(".session-more");
  if(!more||!["ArrowDown","ArrowUp"].includes(e.key))return;
  e.preventDefault();openActions(more,e.key==="ArrowUp");
});
picker.addEventListener("click",e=>{
  const more=e.target.closest("button[data-actions]");
  if(more){openActions(more);return}
  const host=e.target.closest("button[data-host]");
  if(host){hostPage.show(host.dataset.host);return}
  const button=e.target.closest("button[data-session],button[data-shortcut]");
  if(button)choose(button.dataset.session||button.dataset.shortcut);
});
function apply(data){
  const wasArchived=isArchived();
  groups=data.groups;
  overview?.directory();
  // Preserve an explicit target even if it has gone offline.
  if(!id&&autoChoose){
    const preferred=(phone?null:groups.find(g=>g.local))||(groups.length===1?groups[0]:null);
    const main=preferred?.sessions.find(s=>s.main);
    if(main){choose(main.id,false);return}
    if(groups.length)autoChoose=false;
  }
  target=find(id);
  if(wasArchived&&!isArchived())grouping.reveal(target?.group,id);
  if(!wasArchived&&isArchived()){
    media.leave();rememberDraft();
    if(editing?.id===id)appearance.close();
    mobile?.close();dismiss();closePanel();
  }
  drawPicker();
  if(home&&!id){if(!direct?.active())home.show();return}
  if(!target||!data.view){
    media.resetPreviews(true);view=null;list.replaceChildren();
    if(id){
      const saved=labels.get(id);
      heading(saved?.name||"会话暂不可用",(saved?"代理 "+saved.agent+" · ":"")+"已离线");
      welcome("等待代理重新连接","重连后会自动恢复。你也可以选择其他会话。");
    }else if(!groups.length){
      heading("对话","暂无会话");
      welcome("暂无可用会话","电脑上的代理上线后，会话会自动出现在这里。");
    }else{
      heading("选择会话","从列表中选择");
      welcome("选择一个会话",singleColumn()?"选择要使用的电脑和会话。":"从左侧的代理列表中选择会话。",singleColumn());
    }
    controls();return;
  }
  if(data.view.id!==id)throw Error("wrong session");
  const {entry,group}=target;
  const name=agentTitle(group);
  labels.set(id,{name:entry.name,agent:name});
  const fresh=view?.binding!==data.view.binding;
  view=data.view;
  const pending=unconfirmed.get(id);
  const received=pending&&view.turns?.some(t=>t.request===pending.request);
  if(received){
    if(drafts.get(id)===pending.draft&&input.value===pending.text){
      input.value="";media.clear();drafts.delete(id);size();
    }
    unconfirmed.delete(id);issue="";
  }else if(pending&&view.turns&&!pending.checked&&!pending.confirmed){
    issue=missingSend;
  }
  const status=isArchived()?"已归档":!group.ready?"未就绪":view.pending?"处理中":"已就绪";
  heading(entry.name,headerAgent(group),view.control||status==="已就绪"?"":status);
  sub.dataset.tip="代理 "+name+" · "+status;
  list.setAttribute("aria-label",name+" / "+entry.name+" 的消息");
  if(view.turns)render(view.turns,fresh||received);
  if(isArchived())welcome("暂无消息","此会话已归档。");
  else welcome(group.ready?"开始新对话":"会话离线",group.ready?"":"仍可查看记录和编辑草稿，重新上线后即可发送。");
  controls();
  overview?.reveal();
}
// A connection is shared by the directory, independent of the active session.
// Only a transition to an available agent can start a pulse. Keep the static SVG
// in place when motion is disabled, no logo is visible or the optional PNG fails.
let connected=false,connectionSerial=0;
function connection(available){
  if(connected===available)return;
  connected=available;
  const serial=++connectionSerial;
  if(!available||document.hidden||!document.getElementById("mark"))return;
  const reduced=matchMedia("(prefers-reduced-motion: reduce)");
  const marks=Array.from(document.querySelectorAll("svg.brand-icon")).filter(m=>m.getClientRects().length);
  if(reduced.matches||!marks.length)return;
  const strip=new Image();
  strip.onload=()=>{
    if(serial!==connectionSerial||document.hidden||reduced.matches||
        strip.naturalWidth!==128||strip.naturalHeight!==44*128)return;
    const surfaces=[];
    for(const mark of marks){
      if(!mark.getClientRects().length)continue;
      const canvas=document.createElement("canvas"),ctx=canvas.getContext("2d");
      if(!ctx)continue;
      canvas.width=canvas.height=128;
      canvas.className="brand-icon";
      canvas.setAttribute("aria-hidden","true");
      mark.replaceWith(canvas);
      surfaces.push({canvas,mark,ctx});
    }
    if(!surfaces.length)return;
    const start=performance.now();
    let last=-1;
    function draw(now){
      const frame=Math.max(0,Math.floor((now-start)*44/1460));
      if(frame>=44||serial!==connectionSerial||document.hidden||reduced.matches){
        for(const {canvas,mark} of surfaces)canvas.replaceWith(mark);
        return;
      }
      if(frame!==last){
        for(const {ctx} of surfaces){
          ctx.clearRect(0,0,128,128);
          ctx.drawImage(strip,0,128*frame,128,128,0,0,128,128);
        }
        last=frame;
      }
      requestAnimationFrame(draw);
    }
    draw(start);
  };
  strip.src="/42c-flow.png";
}
async function sync(packet,owner,parts){
  if(!packet&&(document.hidden||posting))return;
  let seq=++cycle;
  const key=id,creating=packet?.op==="create-session";
  clearTimeout(poll);
  const ac=new AbortController();
  let timeout;
  const changing=packet?.op==="new-context";
  const moving=packet?.op==="archive"||packet?.op==="unarchive";
  const pinning=packet?.op==="pin"||packet?.op==="unpin";
  const groupingEdit=grouping.isEdit(packet?.op);
  const organizing=moving||pinning||groupingEdit;
  const controlling=packet?.op==="pause"||packet?.op==="resume",cancelling=packet?.op==="cancel-call";
  const styling=packet?.op==="appearance",configuring=packet?.op==="configure";
  if(packet){posting=organizing?"directory":creating?"create":configuring?"configure":styling?"appearance":changing?"new-context":controlling?"control":cancelling?"cancel":true;issue="";controls()}
  try{
    if(parts){
      try{await media.upload(packet,parts,()=>seq===cycle&&id===key)}
      catch(e){
        if(seq===cycle){unconfirmed.delete(key);issue=e.message}
        return;
      }
      if(seq!==cycle||id!==key)return;
    }
    timeout=setTimeout(()=>ac.abort(),parts?60000:8500);
    const headers={"X-Rewire":"node-sessions","X-Rewire-View":"chat-controls-v1"};
    if(owner||key)headers["X-Rewire-Session"]=owner||key;
    if(!packet&&view?.revision)headers["X-Rewire-Revision"]=view.revision;
    if(packet)headers["Content-Type"]="application/json";
    const res=await sessionFetch({cache:"no-store",signal:ac.signal,headers,method:packet?"POST":"GET",body:packet?JSON.stringify(packet):undefined});
    const data=await res.json();
    // Ignore late reads and POST replies from a session that is no longer displayed.
    if(seq!==cycle||key!==id)return;
    canWrite=res.headers.get("X-Rewire-Access")==="write";
    if(groupingEdit){grouping.finish(packet,owner,res.ok,data);return}
    if(organizing){
      if(!res.ok){
        notice(({busy:"请等任务结束后再归档","main-session":"主会话不支持该操作","stale-archive":"会话已变化，请核对列表",
          "stale-pin":"置顶状态已变化，请核对列表",archived:"会话已归档",restricted:"此设备仅可查看会话"})[data.reason]||"操作未生效，请核对会话列表");
        return;
      }
      if(pinning){
        const entry=find(owner)?.entry,pin=packet.op==="pin";
        if(!data.ok||data.id!==owner||!data.pinBinding||!Number.isSafeInteger(data.pinOrder)
          ||(data.pinOrder>0)!==pin||entry?.pinBinding!==packet.binding)throw Error();
        entry.pinOrder=data.pinOrder;entry.pinBinding=data.pinBinding;
        drawPicker();
        notice(pin?"会话已置顶":"已取消置顶");
        const row=picker.querySelector(''[data-shortcut="''+owner+''"]'')||picker.querySelector(''[data-session="''+owner+''"]'');
        row?.scrollIntoView({block:"nearest"});
        return;
      }
      const archiving=packet.op==="archive";
      if(!data.ok||data.id!==owner||!data.archiveBinding||isArchived(data)!==archiving)throw Error();
      if(!archiving)inArchive=false;
      notice(archiving?"会话已归档":"已移回会话列表",archiving?data:null);
      return;
    }
    if(!res.ok){
      if(!packet||!data.reason)throw Error();
      if(data.reason==="archived"){
        unconfirmed.delete(key);issue="会话已归档，本次操作未执行。";view=null;return;
      }
      if(creating){
        editing.error=({"session-exists":"名称已被使用，请换个名称或打开已有会话。","invalid-appearance":"请核对会话名称和图标。",
          "stale-group":"分组已变化，请取消后重新选择分组。",
          reconnected:"电脑已重新连接，请重新打开新建窗口。",missing:"电脑已离线。","not-ready":"代理还未就绪。"})[data.reason]||"未能新建会话，请核对电脑状态。";
        return;
      }
      if(configuring){
        issue=({busy:"会话仍在处理请求，空闲后可切换执行器。","stale-profile":"设置已变化，请核对后再试。","invalid-profile":"当前配置不可用，请重新选择。",restricted:"此设备仅可查看模型设置。",reconnected:"会话连接已变化，请重新打开设置。"})[data.reason]||"未能保存设置，请核对代理状态。";
        view=null;return;
      }
      if(styling){
        issue=({"stale-appearance":"名称或图标已在其他地方更改，请核对后再试。","invalid-appearance":"请核对会话名称和图标。",reconnected:"会话连接已更新，请重新打开设置。"})[data.reason]||"名称和图标未保存，请核对会话状态。";
        view=null;return;
      }
      if(cancelling){
        issue=({"stale-call":"这次调用已结束，其他调用未受影响。","stale-control":"会话状态已变化，请核对当前调用。","upgrade-required":"请先更新执行电脑上的 Rewire。",reconnected:"会话已重新连接，请核对当前调用。"})[data.reason]||"未能取消，请核对会话状态。";
        view=null;return;
      }
      if(controlling){
        issue=({"stale-control":"暂停状态已变化，请核对后再试。","upgrade-required":"请先更新执行电脑上的 Rewire。","reconnected":"会话连接已变化，请刷新后再试。"})[data.reason]||"操作未生效，请核对会话状态。";
        view=null;return;
      }
      if(changing){
        issue=({busy:"会话还有任务在处理，请等它结束后再开启。","not-ready":"执行器尚未就绪。",reconnected:"会话连接或上下文已变化，请核对后再开启。",missing:"会话已离线。","no-context":"当前会话已经是新上下文。","stale-context":"会话已变化，请核对最新消息后再开启。",storage:"无法保存上下文分隔，请检查服务端存储。"})[data.reason]||"未能开启，请核对会话状态。";
        view=null;return;
      }
      if(packet.op==="web-retry"){
        issue="暂时无法重试语音转录，请核对会话和上下文。";view=null;return;
      }
      unconfirmed.delete(key);
      issue=({"invalid-attachment":"附件无法提交，草稿已保留，请检查后重试。","queue-full":"等待的调用过多，请稍后发送。","not-ready":"执行器暂未就绪，请稍后发送。",busy:"当前会话正在处理上一条消息，请稍后再发。",reconnected:"连接已更新，请确认所选会话后再发。",missing:"会话已离线，消息未发送。","invalid-message":"请输入 1 至 8000 个字符。"})[data.reason]||"发送失败，请检查连接。";
      view=null;
      return;
    }
    if(!Array.isArray(data.groups))throw Error();
    if(parts&&(data.view?.id!==key||data.view.binding!==packet.binding||
        !data.view.turns?.some(t=>t.request===packet.request)))throw Error();
    if(creating){
      direct?.leave();
      if(foldedHosts.has(owner))setHostFold(owner,false);
      if(!handset)hostPage.close();
      const group=data.groups.find(g=>g.sessions.some(s=>s.main&&s.id===owner));
      const created=group?.sessions.find(s=>s.id===data.view?.id);
      if(group?.createBinding!==packet.binding||!created||created.main||find(created.id)||
        created.name!==packet.name||created.icon!==packet.icon||!data.view.binding||!Array.isArray(data.view.turns))throw Error();
      if(packet.folder&&group.outline?.members[created.id]!==packet.folder)throw Error();
      grouping.reveal(group,created.id);
      autoChoose=false;
      setChoice(created.id);
      seq=cycle;
      if(singleColumn())closePicker();else toggle(false);
    }
    if(configuring&&(data.view?.id!==key||!data.view.binding||data.view.execution?.serial!==packet.serial+1
      ||(data.view.binding!==packet.binding)!==(executorOf(view.execution.current)!==executorOf(packet.settings))
      ||executorOf(data.view.execution.current)!==executorOf(packet.settings)
      ||Object.keys(packet.settings).some(k=>data.view.execution.current[k]!==packet.settings[k])))throw Error();
    if(styling){
      const entry=data.groups.flatMap(g=>g.sessions).find(s=>s.id===key);
      if(data.view?.id!==key||data.view.binding!==packet.binding||entry?.name!==packet.name
        ||entry.icon!==packet.icon||entry.appearanceVersion!==packet.appearanceVersion+1)throw Error();
    }
    if(cancelling&&(data.view?.id!==key||data.view.binding!==packet.binding||!data.view.control||
        data.view.control.currentCall?.id===packet.callId&&data.view.control.currentCall.canCancel))throw Error();
    if(controlling&&(data.view?.id!==key||data.view.binding!==packet.binding||data.view.control?.paused!==(packet.op==="pause")||data.view.control.version===packet.controlVersion))throw Error();
    if(changing&&(!data.view?.stored||!data.view.binding||data.view.binding===packet.binding
        ||!data.view.revision||data.view.revision===packet.revision||data.view.turns?.at(-1)?.contextAfter!==true))throw Error();
    apply(data);
    connection(data.groups.some(g=>g.ready&&g.sessions.some(s=>s.online!==false)));
  }catch{
    if(seq!==cycle)return;
    if(groupingEdit){grouping.failed("操作结果暂未确认，请先核对分组。");return}
    if(organizing){notice("结果暂未确认，请核对会话列表");return}
    if(!packet){connection(false);overview?.offline()}
    if(creating&&editing){
      editing.error="尚未确认创建结果，请先核对会话列表。";
      return;
    }
    if(configuring)issue="设置保存结果暂未确认，请核对当前模型。";
    else if(styling)issue="保存结果暂未确认，请核对名称和图标。";
    else if(changing)issue="开启结果暂未确认，请查看会话末尾的分隔提示。";
    else if(cancelling)issue="取消结果暂未确认，请核对当前调用。";
    else if(controlling)issue="操作结果暂未确认，请核对会话状态。";
    else if(packet)issue=uncertainSend;
    view=null;
    heading(title.textContent,"服务暂不可用，正在重试");
    el("room-status").textContent="";
    welcome("正在重连","请检查与 Rewire 服务的连接。");
    if(home&&!id&&!direct?.active())home.show(true);
  }finally{
    clearTimeout(timeout);
    if(seq===cycle){
      posting=false;controls();
      if(overview)drawPicker();
      if(packet&&!organizing&&!controlling&&!cancelling&&!styling&&!configuring&&!appearance.open&&view&&target?.group.ready&&!matchMedia("(pointer: coarse)").matches)input.focus({preventScroll:true});
      if(!document.hidden)poll=setTimeout(()=>sync(),organizing?0:view?.pending||packet||view?.control?.currentCall?1100:3000);
    }
  }
}
function submit(){
  if(isArchived()||appearance.open||dialog.open||el("host-dialog").open||phonePicker.open||mobile?.isOpen()||editor||send.disabled||!view||view.id!==id)return;
  const text=input.value,draft=rememberDraft();
  let pending=unconfirmed.get(id);
  if(!pending||pending.text!==text||((pending.draft?.parts||draft?.parts)&&pending.draft!==draft)){
    const request=Array.from(crypto.getRandomValues(new Uint8Array(16)),n=>n.toString(16).padStart(2,"0")).join("");
    pending={request,text};
    unconfirmed.set(id,pending);
  }
  pending.draft=draft;
  if(overview)pending.checked=false;
  const packet={request:pending.request,text,binding:view.binding};
  if(draft?.parts)packet.op="web-send";
  sync(packet,null,draft?.parts);
}
input.addEventListener("input",()=>{
  rememberDraft(true);
  size();issue="";controls();
});
// Keep desktop Enter semantics when the textarea becomes a mixed draft.
// Buttons embedded in chips and IME candidate confirmation own their Enter key.
function sendOnEnter(e){
  if(handset||e.target!==e.currentTarget||e.defaultPrevented||e.key!=="Enter"||e.shiftKey||e.isComposing||e.keyCode===229)return;
  e.preventDefault();
  if(!e.repeat)submit();
}
input.addEventListener("keydown",sendOnEnter);
send.addEventListener("click",submit);
function resume(){
  if(document.hidden){clearTimeout(poll);progress.clear();return}
  if(!posting)sync();
}
document.addEventListener("visibilitychange",resume);
window.addEventListener("pagehide",()=>progress.clear());
window.addEventListener("pageshow",event=>{if(event.persisted)resume()});
window.addEventListener("online",resume);
if(location.hash&&["#session","#glossary","#updates","#top"].includes(location.hash))
  history.replaceState(history.state,"",location.pathname+location.search);
// Only delay visual feedback. Native taps, scrolling and the queue drag keep their own handlers.
function setupPhonePresses(){
  let press=null;
  const passive={capture:true,passive:true};
  function release(){
    if(!press)return;
    clearTimeout(press.timer);
    press.button.classList.remove("pressing");
    press=null;
  }
  document.addEventListener("pointerdown",e=>{
    release();
    if(!e.isPrimary||e.button!==0)return;
    const button=e.target.closest(''button,[role="button"]'');
    if(!button||button.matches('':disabled,[aria-disabled="true"]''))return;
    const scroller=button.closest("#phone-home")||button.closest("#session-list,.sheet-body,#history,#mixed-editor,#phone-steps,#queue-rows,#welcome,#dm-list,#dm-feed,#group-menu,#archive-menu");
    press={button,scroller,id:e.pointerId,x:e.clientX,y:e.clientY};
    const show=()=>{
      if(button.isConnected&&!button.disabled)button.classList.add("pressing");
    };
    if(scroller&&e.pointerType!=="mouse")press.timer=setTimeout(show,80);
    else show();
  },passive);
  document.addEventListener("pointermove",e=>{
    if(!press||press.id!==e.pointerId)return;
    const {button,scroller,x,y}=press;
    // Touch capture keeps the original target even after the finger leaves the button.
    if((scroller&&Math.hypot(e.clientX-x,e.clientY-y)>=8)||
        !button.contains(document.elementFromPoint(e.clientX,e.clientY)))release();
  },passive);
  for(const type of ["pointerup","pointercancel","lostpointercapture"]){
    document.addEventListener(type,e=>{if(press?.id===e.pointerId)release()},passive);
  }
  document.addEventListener("scroll",e=>{if(press?.scroller===e.target)release()},passive);
  document.addEventListener("visibilitychange",release);
  window.addEventListener("blur",release);
  window.addEventListener("pagehide",release);
}
// Some touch browsers skip overscroll containment on a panel that fits its contents.
// Only let a vertical gesture travel as far as the dialog it started in.
function setupPhoneDialogScroll(){
  for(const panel of document.querySelectorAll("dialog")){
    function contain(event,dy){
      if(!event.cancelable||!dy||window.visualViewport?.scale>1.01)return;
      for(let node=event.target;node;node=node.parentElement){
        const limit=node.scrollHeight-node.clientHeight;
        if(limit>0&&(dy>0?node.scrollTop<limit:node.scrollTop>0)&&
            /^(auto|scroll)$/.test(getComputedStyle(node).overflowY))return;
        if(node===panel)break;
      }
      event.preventDefault();
    }
    let previous;
    const single=e=>e.touches.length===1?e.touches[0]:null;
    panel.addEventListener("touchstart",e=>{previous=single(e)},{passive:true,capture:true});
    panel.addEventListener("touchmove",e=>{
      const from=previous;
      previous=single(e);
      if(!from||!previous)return;
      const dy=from.clientY-previous.clientY;
      if(Math.abs(dy)>Math.abs(from.clientX-previous.clientX))contain(e,dy);
    },{passive:false,capture:true});
    panel.addEventListener("wheel",e=>{
      if(!e.ctrlKey&&Math.abs(e.deltaY)>Math.abs(e.deltaX))contain(e,e.deltaY);
    },{passive:false});
  }
}
// Keep one directory, including its archive navigation, across both phone views.
function mountPhoneDirectory(container){
  if(direct){
    const tabs=el("directory-tabs");
    if(container===phonePicker)el("picker-close").before(tabs);
    else container.append(tabs);
    container.append(direct.section);
  }
  container.append(archiveBack,picker,archiveOpen);
}
function archiveNavigation(){
  archiveOpen.hidden=showChats||inArchive||!groups.some(g=>Array.isArray(g.archivedSessions));
  archiveBack.hidden=showChats||!inArchive;
}
function directoryTab(chats){
  if(!handset||!direct)return;
  showChats=chats;
  picker.hidden=chats;
  direct.section.hidden=!chats;
  el("sessions-tab").setAttribute("aria-pressed",String(!chats));
  el("chats-tab").setAttribute("aria-pressed",String(chats));
  el("picker-title").textContent=chats?"账号聊天":"切换会话";
  archiveNavigation();
}
// The phone layout reuses the live controls and their existing permission checks.
function setupPhone(){
  const root=document.documentElement,bar=el("phone-caption"),details=el("phone-details"),more=el("phone-more");
  const sheet=el("phone-sheet"),heading=el("sheet-title"),back=el("sheet-back");
  const info=el("phone-info"),actions=el("phone-actions"),state=el("presence");
  const config=el("phone-config"),quickModel=el("phone-model"),quickUsage=el("phone-usage");
  const viewport=window.visualViewport;
  root.classList.add("handset");
  setupPhonePresses();
  setupPhoneDialogScroll();
  el("picker-open").hidden=true;
  bar.hidden=false;
  // Tapping the static mark should not take focus from a draft.
  bar.querySelector(".brand-icon").addEventListener("pointerdown",e=>e.preventDefault());
  el("caption").setAttribute("aria-label","当前会话");
  info.querySelector(".sheet-identity").append(state);
  info.append(strip);
  details.after(togglePause);
  el("install").removeAttribute("role");
  menuAppearance.after(el("install"));
  mountPhoneDirectory(phonePicker);
  room.append(archiveNotice);
  room.querySelector(".picker-foot").remove();
  phonePicker.querySelector(".sheet-head").append(el("picker-close"));
  phonePicker.addEventListener("cancel",e=>{e.preventDefault();if(inArchive&&!showChats)showArchive(false);else closePicker()});
  onBackdrop(phonePicker,closePicker);
  actionSheet.append(archiveMenu,el("group-menu"));
  for(const item of actionSheet.querySelectorAll("[role]"))item.removeAttribute("role");
  const dismissActions=()=>{hideActions(true);grouping.hideMenu(true)};
  el("session-actions-close").addEventListener("click",dismissActions);
  actionSheet.addEventListener("cancel",e=>{e.preventDefault();dismissActions()});
  onBackdrop(actionSheet,dismissActions);
  quickModel.addEventListener("click",()=>openPanel(model,modelPanel));
  quickUsage.addEventListener("click",()=>openPanel(usage,usagePanel));
  input.setAttribute("enterkeyhint","enter");
  send.removeAttribute("aria-keyshortcuts");
  // Preserve the draft selection without cancelling WebKit''s synthesized tap.
  for(const surface of [send,activity])surface.addEventListener("mousedown",e=>{
    if(e.target.closest("button")&&(document.activeElement===input||document.activeElement===media.box))e.preventDefault();
  });

  // A shortcut opens the requested panel directly. Save/cancel returns to chat.
  let direct=false;
  function panelChanged(){
    const panel=!modelPanel.hidden?modelPanel:!usagePanel.hidden?usagePanel:null;
    if(!panel&&direct){
      direct=false;
      if(sheet.open)sheet.close();
    }
    sheet.toggleAttribute("data-panel",!!panel);
    const choices=panel===modelPanel&&el("back-options");
    back.hidden=panel?(direct&&!choices):info.hidden;
    heading.textContent=choices?choices.textContent:panel?panel.getAttribute("aria-label"):info.hidden?"更多操作":"会话详情";
    back.setAttribute("aria-label",choices?"返回模型设置":panel?"返回会话详情":"返回更多操作");
    sheet.querySelector(".sheet-body").scrollTop=0;
  }
  function show(section){
    if(!sheet.open)direct=!modelPanel.hidden||!usagePanel.hidden;
    info.hidden=section!==info;
    actions.hidden=section!==actions;
    panelChanged();
    if(!sheet.open)sheet.showModal();
    heading.focus({preventScroll:true});
  }
  function close(){
    if(!sheet.open)return;
    sheet.close();
    closePanel();
  }
  details.addEventListener("click",()=>show(info));
  more.addEventListener("click",()=>show(actions));
  back.addEventListener("click",()=>{
    if(editor&&editor.page!=="overview")el("back-options").click();
    else if(modelPanel.hidden&&usagePanel.hidden)show(actions);
    else closePanel(true);
  });
  el("sheet-close").addEventListener("click",close);
  sheet.addEventListener("cancel",e=>{e.preventDefault();close()});
  onBackdrop(sheet,close);
  // Release the modal before opening the appearance or installation dialog.
  actions.addEventListener("click",e=>{
    const button=e.target.closest("button");
    if(button&&button!==details)close();
  },true);
  function update(){
    const c=isArchived()?null:view?.control,device=sub.textContent;
    details.disabled=!view||view.id!==id;
    if(info.hidden===false&&details.disabled)close();
    if(!c){
      state.dataset.state="offline";
      state.textContent=el("room-status").textContent;
      state.title=state.textContent;
    }
    state.hidden=!state.textContent;
    el("phone-agent").textContent=device;
    el("sheet-name").textContent=title.textContent;
    el("sheet-agent").textContent=device;
    togglePause.hidden=!c||!canWrite;
    config.hidden=!c;
    if(!c)return;
    quickModel.hidden=model.hidden;
    quickModel.disabled=model.disabled||!view.binding;
    if(!model.hidden){
      el("phone-model-name").textContent=el("model-title").textContent;
      el("phone-effort").textContent=el("effort").textContent;
      el("phone-fast").hidden=!view.execution.current.fast;
      quickModel.setAttribute("aria-label",model.getAttribute("aria-label"));
    }
    quickUsage.disabled=usage.disabled;
    quickUsage.setAttribute("aria-label",usage.getAttribute("aria-label"));
    quickUsage.classList.toggle("nearly-full",usage.classList.contains("nearly-full"));
    el("phone-percent").textContent=el("percent").textContent;
  }

  // A software keyboard can shrink the visual viewport without changing 100dvh.
  // Keep a reader''s scroll position. Follow the bottom only if already there.
  let beforeKeyboard=0;
  for(const field of [input,media.box]){
    field.addEventListener("focus",()=>{beforeKeyboard=viewport?.height||innerHeight});
    field.addEventListener("blur",()=>{beforeKeyboard=0;resize()});
  }
  function fit(){
    if(viewport&&Math.abs(viewport.scale-1)>.01)return;
    const h=viewport?.height||innerHeight,top=viewport?.offsetTop||0;
    const old=list.scrollTop,atEnd=list.scrollHeight-old-list.clientHeight<32;
    root.style.setProperty("--phone-height",h+"px");
    root.style.setProperty("--phone-top",top+"px");
    root.classList.toggle("keyboard",Math.max(beforeKeyboard,innerHeight)-h>100);
    root.classList.toggle("short-view",h<480);
    const active=document.activeElement;
    if(active?.matches("#appearance-name,#group-name,#project-name,#project-path")){
      active.scrollIntoView({block:"nearest",inline:"nearest"});
    }
    size();
    progress.fit();
    list.scrollTop=atEnd?list.scrollHeight:old;
  }
  let frame;
  function resize(){
    if(!frame)frame=requestAnimationFrame(()=>{frame=0;fit()});
  }
  viewport?.addEventListener("resize",resize);
  viewport?.addEventListener("scroll",resize);
  window.addEventListener("resize",resize);
  window.addEventListener("pageshow",resize);
  fit();
  return {update,close,panelChanged,showInfo:()=>show(info),isOpen:()=>sheet.open};
}
// Both layouts share the same editor, per-session drafts and send receipts.
// A single non-editable chip occupies one cursor position, regardless of its label.
function createMedia(){
  const add=el("attach"),pick=el("phone-files"),mic=el("voice"),box=el("mixed-editor");
  const meter=el("recorder"),clock=el("voice-clock"),levels=el("voice-levels");
  const pause=el("pause-voice"),stop=el("finish-voice"),cancel=el("discard-voice");
  const limit=8*1024*1024,block=393216,rate=16000,maxSamples=5*3600*rate;
  const local=new Map();
  const secureMessage="麦克风需要 HTTPS。切换入口前请先保留草稿。";
  let serial=0,anchor=[0,0],choosing=null,rec=null,player=null,progress="",retrieving=null;
  function notify(message){issue=message;controls()}
  function title(button,name){
    button.setAttribute("aria-label",name);
    button.dataset.tip=name;
  }
  if(handset)title(add,"添加附件");
  else{
    add.after(meter);
    box.setAttribute("aria-keyshortcuts","Enter");
    for(const b of [pause,stop,cancel])b.dataset.tip=b.getAttribute("aria-label");
  }
  for(let i=0;i<24;i++)levels.append(document.createElement("i"));

  function append(parts,item){
    if(typeof item==="string"){
      if(!item)return;
      const prev=parts.at(-1);
      if(prev?.kind==="text")prev.text+=item;
      else parts.push({kind:"text",text:item});
    }else if(item)parts.push(item);
  }
  const width=p=>p.kind==="text"?p.text.length:1;
  const length=parts=>parts.reduce((n,p)=>n+width(p),0);
  const value=parts=>parts.map(p=>p.kind==="text"?p.text:"").join("");
  function read(root=box){
    if(root===box&&box.hidden)return input.value?[{kind:"text",text:input.value}]:[];
    const parts=[];
    function visit(n){
      if(n.nodeType===3){append(parts,n.data);return}
      if(n.dataset?.part){
        const part=local.get(n.dataset.part);
        if(part)append(parts,part);
        return;
      }
      if(n.nodeName==="BR"){if(!n.hasAttribute("data-tail")&&(n.nextSibling||n.previousSibling))append(parts,"\n");return}
      if((n.nodeName==="DIV"||n.nodeName==="P")&&n!==root&&n.previousSibling)append(parts,"\n");
      for(const child of n.childNodes)visit(child);
    }
    visit(root);
    return parts;
  }
  function caret(){
    if(box.hidden)return [input.selectionStart,input.selectionEnd];
    const s=getSelection();
    if(!s?.rangeCount)return anchor;
    const r=s.getRangeAt(0);
    if(!box.contains(r.commonAncestorContainer))return anchor;
    const count=(node,n)=>{
      const prefix=document.createRange();
      prefix.selectNodeContents(box);prefix.setEnd(node,n);
      return length(read(prefix.cloneContents()));
    };
    const a=count(r.startContainer,r.startOffset);
    anchor=[a,r.collapsed?a:count(r.endContainer,r.endOffset)];
    return anchor;
  }
  function select(range,focus){
    anchor=range;
    const field=box.hidden?input:box;
    if(focus&&!field.matches(":focus"))field.focus({preventScroll:true});
    if(box.hidden){input.setSelectionRange(...range);return}
    if(!field.matches(":focus"))return;
    function point(offset){
      let index=0;
      for(const n of box.childNodes){
        const text=n.nodeType===3,span=text?n.length:1;
        if(text&&offset<=span)return [n,offset];
        if(!offset)return [box,index];
        offset-=span;index++;
      }
      return [box,index];
    }
    const r=document.createRange();
    r.setStart(...point(range[0]));r.setEnd(...point(range[1]));
    const s=getSelection();s.removeAllRanges();s.addRange(r);
    const rect=r.getBoundingClientRect(),bounds=box.getBoundingClientRect();
    if(rect.height&&rect.bottom>bounds.bottom)box.scrollTop+=rect.bottom-bounds.bottom+3;
    if(rect.height&&rect.top<bounds.top)box.scrollTop-=bounds.top-rect.top;
  }
  function snapshot(){
    if(box.hidden)return null;
    const [start,end]=caret();
    return {parts:read(),start,end,top:box.scrollTop};
  }
  function paint(parts,range,focus=false){
    local.clear();box.replaceChildren();
    const rich=parts.some(p=>p.kind!=="text");
    input.value=value(parts);
    input.hidden=rich;box.hidden=!rich;
    if(rich&&!input.disabled&&box.contentEditable!=="true")box.contentEditable="true";
    if(rich){
      for(const p of parts){
        if(p.kind!=="text")local.set(p.uid,p);
        sentParts(box,[p],bind,true);
      }
      // Without a real final line box, mobile engines insert before a
      // trailing newline even when the Range reports the correct offset.
      if(parts.at(-1)?.text?.endsWith("\n")){
        const tail=document.createElement("br");
        tail.dataset.tail="";box.append(tail);
      }
    }
    select(range,focus);
    if(!focus&&rich)box.scrollTop=box.scrollHeight;
    if(player?.local&&!local.has(player.key))silence();
  }
  function restore(draft){
    const start=draft?.start||0;
    paint(draft?.parts||[{kind:"text",text:draft?.value||""}],[start,draft?.end??start]);
    if(!box.hidden)box.scrollTop=draft?.top||0;
  }
  function edit(parts,range,focus){
    paint(parts,range,focus);
    rememberDraft(true);issue="";size();controls();
  }
  function splice(incoming,[a,b]=caret(),focus=false){
    const left=[],right=[];
    let i=0;
    for(const p of read()){
      const end=i+width(p);
      if(p.kind==="text"){
        append(left,p.text.slice(0,Math.max(0,a-i)));
        append(right,p.text.slice(Math.max(0,b-i)));
      }else if(end<=a)left.push(p);
      else if(i>=b)right.push(p);
      i=end;
    }
    const parts=[];
    for(const p of [...left,...incoming,...right])append(parts,p.kind==="text"?p.text:p);
    const files=parts.filter(p=>p.kind!=="text");
    if(files.length>16)return notify("每条消息最多添加 16 个附件，含语音。");
    if(files.reduce((n,p)=>n+(p.kind==="file"?p.size:0),0)>limit)return notify("普通附件合计不能超过 8 MiB。");
    if(value(parts).length>8000)return notify("文字最多 8000 个字符。");
    const at=length(left)+length(incoming);
    edit(parts,[at,at],focus);
  }
  function erase(uid){
    let i=0;
    for(const p of read()){
      if(p.uid===uid){splice([],[i,i+1],box.matches(":focus"));return}
      i+=width(p);
    }
  }
  document.addEventListener("selectionchange",()=>{if(!box.hidden&&box.matches(":focus"))caret()});
  box.addEventListener("focus",()=>{if(getSelection()?.rangeCount===0)select(anchor,false)});
  box.addEventListener("input",()=>{
    const parts=read(),range=caret();
    if(!parts.some(p=>p.kind!=="text")){edit(parts,range,true);return}
    input.value=value(parts);
    for(const [key,p] of local)if(!parts.includes(p)){
      local.delete(key);if(player?.key===key)silence();
    }
    rememberDraft(true);issue="";controls();
  });
  box.addEventListener("beforeinput",event=>{
    if(!event.cancelable||event.isComposing)return;
    const type=event.inputType;
    if(type==="insertParagraph"||type==="insertLineBreak"){
      event.preventDefault();splice([{kind:"text",text:"\n"}],caret(),true);
    }else if(type==="deleteContentBackward"||type==="deleteContentForward"){
      const [a,b]=caret(),at=type==="deleteContentBackward"?a-1:a;
      let i=0;
      for(const p of read()){
        if(p.kind!=="text"&&(a===b?i===at:i>=a&&i<b)){
          event.preventDefault();splice([],a===b?[at,at+1]:[a,b],true);return;
        }
        i+=width(p);
      }
    }else if(type==="insertFromDrop"||type.startsWith("format")||type.startsWith("history")){
      event.preventDefault();
    }
  });
  box.addEventListener("drop",e=>e.preventDefault());
  // Files win over the text/HTML previews supplied by the same paste.
  // A pasted path is plain text. Only read bytes provided by this event.
  function paste(e){
    const data=e.clipboardData;
    if(!data||e.defaultPrevented)return;
    if(input.disabled||rec){e.preventDefault();return}
    const files=Array.from(data.files||[]);
    if(!files.length){
      for(const item of data.items||[]){
        const file=item.kind==="file"&&item.getAsFile();
        if(file)files.push(file);
      }
    }
    if(files.length){
      e.preventDefault();
      insertFiles(files,caret());
      return;
    }
    if(box.hidden)return; // Keep native textarea selection, undo and plain-text paste.
    e.preventDefault();
    const text=data.getData("text/plain").replace(/\r\n?/g,"\n");
    if(text)splice([{kind:"text",text}],caret(),true);
  }
  for(const field of [input,box])field.addEventListener("paste",paste);
  function insertFiles(files,range){
    if(!files.length||input.disabled||rec)return;
    if(files.some(f=>!f.name||Array.from(f.name).length>255||/[\x00-\x1f/\\:]/.test(f.name)))
      return notify("文件名过长或含有不支持的符号，请改名后再选。");
    splice(files.map(blob=>({kind:"file",uid:String(++serial),name:blob.name,size:blob.size,blob})),range,!handset);
  }
  for(const button of [add,mic])button.addEventListener("pointerdown",()=>{if(!box.hidden)caret()});
  add.addEventListener("click",()=>{
    choosing={id,range:caret()};pick.value="";pick.click();
  });
  pick.addEventListener("change",()=>{
    if(choosing&&choosing.id===id)insertFiles([...pick.files],choosing.range);
    choosing=null;pick.value="";
  });

  // Keep PCM in short immutable chunks. Dropping the microphone on pause
  // leaves the sample clock and completed chunks untouched.
  function header(samples,hz){
    const bytes=new ArrayBuffer(44),v=new DataView(bytes);
    const tag=(at,name)=>Array.from(name,(x,i)=>v.setUint8(at+i,x.charCodeAt(0)));
    const u32=(i,x)=>v.setUint32(i,x,true),u16=(i,x)=>v.setUint16(i,x,true);
    tag(0,"RIFF");u32(4,samples*2+36);tag(8,"WAVEfmt ");u32(16,16);
    u16(20,1);u16(22,1);u32(24,hz);u32(28,hz*2);u16(32,2);u16(34,16);
    tag(36,"data");u32(40,samples*2);
    return bytes;
  }
  function flush(r){
    if(!r.used)return;
    r.pieces.push(new Blob([r.buffer.subarray(0,r.used)]));
    r.used=0;
  }
  async function longWave(pieces,n){
    // The provider accepts at most 500 MB. Only very long takes use 8 kHz.
    const out=[header(Math.floor(n/2),8000)];
    for(let i=0;i<pieces.length;i++){
      const source=new Int16Array(await pieces[i].arrayBuffer());
      const dest=new Int16Array(source.length>>1);
      for(let j=0;j<dest.length;j++)dest[j]=(source[j*2]+source[j*2+1])>>1;
      out.push(new Blob([dest]));pieces[i]=null;
    }
    return new Blob(out,{type:"audio/wav"});
  }
  function wave(r){
    flush(r);
    const size=r.samples*2+44,small=size<=500000000;
    const p={kind:"voice",uid:String(++serial),name:"voice.wav",size:small?size:44+2*Math.floor(r.samples/2),
      millis:Math.floor(r.samples*1000/rate)};
    if(small)p.blob=new Blob([header(r.samples,rate),...r.pieces],{type:"audio/wav"});
    else p.ready=longWave(r.pieces,r.samples).then(blob=>p.blob=blob,()=>null);
    return p;
  }
  function release(r){
    const segment=r.segment;
    r.segment=null;
    if(!segment)return;
    if(segment.processor){
      segment.processor.onaudioprocess=null;
      segment.processor.disconnect();
    }
    segment.source?.disconnect();
    segment.stream?.getTracks().forEach(t=>t.stop());
    segment.ctx?.close().catch(()=>{});
  }
  function tick(r){
    if(rec!==r)return;
    const loading=r.status==="opening",paused=r.status==="paused";
    const stalled=!paused&&!loading&&performance.now()-r.last>1600;
    const elapsed=duration(r.samples/rate,false);
    const prefix=paused?"已暂停":stalled?"等待音频":"正在录音";
    clock.textContent=handset?(loading?"正在连接":stalled?"等待音频":elapsed):
      loading?(r.samples?"正在继续录音…":"正在启动麦克风…"):prefix+" "+elapsed;
    meter.classList.toggle("paused",paused);
    pause.disabled=loading;
    stop.disabled=loading&&!r.samples;
    levels.hidden=loading||paused||stalled;
    if(!levels.hidden){
      const bars=levels.children;
      for(let i=0;i<bars.length-1;i++)bars[i].style.height=bars[i+1].style.height||"3px";
      bars[bars.length-1].style.height=3+Math.round(18*Math.min(1,Math.sqrt(r.volume)*2))+"px";
    }
  }
  function hold(r){
    release(r);r.status="paused";
    title(pause,"继续录音");
    pause.replaceChildren(actionIcon("play"));
    tick(r);
  }
  function finish(save=true,quiet=false){
    const r=rec;
    if(!r)return;
    rec=null;clearInterval(r.timer);release(r);
    meter.hidden=true;
    if(save&&r.samples>=rate/10){
      const p=wave(r);
      if(!handset&&!quiet)controls(); // Re-enable the editor before restoring the desktop caret.
      splice([p],r.range,!handset&&!quiet);
    }else if(save&&!quiet)issue="录音过短或没有收到声音，请重新录制。";
    controls();
  }
  function feed(r,pcm,hz){
    let energy=0;
    for(let i=0;i<pcm.length;i++){
      const sample=pcm[i];
      energy+=sample*sample;
      r.sum+=sample;r.count++;r.phase+=rate;
      if(r.phase<hz)continue;
      r.phase-=hz;
      const value=r.sum/r.count;
      r.buffer[r.used++]=Math.round(Math.max(-1,Math.min(1,value))*(value<0?32768:32767));
      r.sum=0;r.count=0;
      if(r.used===r.buffer.length)flush(r);
      if(++r.samples===maxSamples){finish();return}
    }
    r.last=performance.now();
    r.volume=Math.sqrt(energy/pcm.length);
  }
  async function begin(r){
    issue="";
    const seg={};
    r.segment=seg;r.status="opening";r.volume=0;r.phase=r.count=r.sum=0;
    pause.replaceChildren(actionIcon("pause"));title(pause,"暂停录音");
    meter.hidden=false;tick(r);controls();
    try{
      const Context=window.AudioContext||window.webkitAudioContext;
      seg.ctx=new Context();
      // Start both operations during the initiating touch on iOS.
      const resumed=seg.ctx.resume();
      resumed.catch(()=>{});
      const stream=await navigator.mediaDevices.getUserMedia({audio:{channelCount:1}});
      if(r.segment!==seg){stream.getTracks().forEach(t=>t.stop());return}
      seg.stream=stream;
      await resumed;
      if(r.segment!==seg)return;
      seg.source=seg.ctx.createMediaStreamSource(stream);
      seg.processor=seg.ctx.createScriptProcessor(4096,1,1);
      seg.processor.onaudioprocess=event=>{
        if(r.segment===seg)feed(r,event.inputBuffer.getChannelData(0),event.inputBuffer.sampleRate);
      };
      seg.source.connect(seg.processor);
      // The unmodified output buffer is silence, never a microphone monitor.
      seg.processor.connect(seg.ctx.destination);
      stream.getAudioTracks()[0].onended=()=>{
        if(r.segment===seg){hold(r);notify("麦克风已断开，可以继续录音或结束并插入。")}
      };
      r.status="active";r.last=performance.now();tick(r);
    }catch(error){
      if(r.segment!==seg)return;
      if(r.samples)hold(r);else finish(false);
      notify(error.name==="NotAllowedError"?"没有麦克风权限，请在浏览器设置中允许录音。":"麦克风无法启动，请检查设备和浏览器权限。");
    }
  }
  mic.addEventListener("click",()=>{
    if(rec||input.disabled)return;
    if(!window.isSecureContext)return notify(secureMessage);
    if(!navigator.mediaDevices?.getUserMedia||!(window.AudioContext||window.webkitAudioContext))
      return notify("当前浏览器不支持录音，可用「＋」选择音频文件。");
    if(local.size>=16)return notify("每条消息最多 16 个附件，含语音。");
    silence();
    const range=caret();
    if(document.activeElement===box||document.activeElement===input)document.activeElement.blur();
    for(const bar of levels.children)bar.style.height="3px";
    const r=rec={range,pieces:[],buffer:new Int16Array(65536),samples:0,used:0};
    r.timer=setInterval(()=>tick(r),95);
    begin(r);
  });
  cancel.addEventListener("click",()=>finish(false));
  pause.addEventListener("click",()=>{
    if(rec?.status==="active")hold(rec);else if(rec?.status==="paused")begin(rec);
  });
  stop.addEventListener("click",()=>finish());
  document.addEventListener("visibilitychange",()=>{
    if(document.hidden&&rec&&rec.status!=="paused")hold(rec);
    if(document.hidden)silence();
  });
  window.addEventListener("pagehide",()=>{if(rec)hold(rec);silence()});

  const problems={
    restricted:"此设备仅可查看会话。",reconnected:"连接已更新，请核对会话后重试。",
    missing:"找不到会话或附件。","invalid-attachment":"附件不完整或格式不正确，请重新发送。",
    "not-ready":"会话暂未就绪，请稍后重试。","upload-busy":"上传较多，请稍后再试。",
    "stale-context":"当前上下文已变化，无法重试这条语音。","queue-full":"任务队列已满，请稍后再试。"
  };
  async function request(key,binding,op,payload){
    const controller=new AbortController(),timer=setTimeout(()=>controller.abort(),60000);
    try{
      const headers={"X-Rewire":"node-sessions","X-Rewire-View":"chat-controls-v1",
        "X-Rewire-Session":key,"Content-Type":"application/json"};
      if(op==="web-block")headers["X-Rewire-Upload"]="block-v1";
      const res=await sessionFetch({method:"POST",headers,cache:"no-store",
        body:JSON.stringify({...payload,binding,op}),signal:controller.signal});
      const data=await res.json();
      if(!res.ok||data.ok!==true)throw Error(problems[data.reason]||"附件处理失败，请稍后重试。");
      return data;
    }finally{clearTimeout(timer)}
  }
  // Only turn-scoped reply metadata can reach these controls. No URL from
  // Markdown is ever passed to the browser as an image source.
  const previews=new Map();
  let viewer=null,watch=null;
  function resetPreviews(clear=false){
    watch?.disconnect();watch=null;
    if(clear){previews.clear();viewer?.close()}
  }
  function imageSource(blob,mime){
    return new Promise((resolve,reject)=>{
      const reader=new FileReader();
      reader.onerror=()=>reject(Error());
      reader.onload=()=>resolve(reader.result);
      reader.readAsDataURL(blob.slice(0,blob.size,mime));
    });
  }
  async function enlarge(file,alt,thumbnail){
    if(!view||!canWrite||viewer)return;
    const panel=viewer=document.createElement("dialog"),bar=document.createElement("header");
    panel.className="picture-viewer";panel.autofocus=true;
    panel.setAttribute("aria-label","图片预览 · "+file.name);
    const info=label("div","","picture-info"),name=label("bdi",file.name);
    const details=label("span","","picture-details");
    const size=file.size<1024?file.size+" B":file.size<1048576?
      Math.ceil(file.size/1024)+" KB":Number((file.size/1048576).toFixed(2))+" MB";
    name.title=file.name;details.textContent=size;info.append(name,details);
    const zoom=label("button","","picture-zoom"),zoomText=label("span","");
    zoom.append(zoomText);
    function zoomLabel(actual){
      const caption=actual?"适应窗口":"原始大小";
      zoomText.textContent=caption;zoom.title=caption;
      zoom.setAttribute("aria-label",caption);
      zoom.dataset.short=actual?"适应":"1:1";
    }
    zoomLabel(false);
    const save=label("button","","picture-save"),close=label("button","","picture-close");
    save.append(actionIcon("download"),label("span","保存原图"));
    save.setAttribute("aria-label","保存原图");save.title="保存原图";
    close.append(actionIcon("close"));
    close.setAttribute("aria-label","关闭");close.title="关闭";
    zoom.disabled=save.disabled=true;
    bar.append(info,zoom,save,close);
    const stage=label("div","","picture-stage"),loading=label("div","","picture-loading");
    loading.setAttribute("role","status");
    loading.append(actionIcon("spinner","spinner"),label("span","正在读取原图…","sr-only"));
    // Use the same frame for fit and 1:1, even after a resize or orientation change.
    function aspect(img){
      panel.style.setProperty("--picture-ratio",img.naturalWidth/img.naturalHeight);
    }
    if(thumbnail?.naturalHeight){
      aspect(thumbnail);
      const copy=thumbnail.cloneNode();
      copy.alt="";copy.className="picture-placeholder";stage.append(copy);
    }
    stage.append(loading);panel.append(bar,stage);document.body.append(panel);
    let original;
    const active=()=>viewer===panel&&panel.open&&canWrite;
    panel.addEventListener("close",()=>{panel.remove();viewer=null},{once:true});
    close.onclick=()=>panel.close();
    // Require both ends of the gesture outside, so a scroll cannot dismiss the viewer.
    const outside=e=>{
      if(e.target!==panel)return false;
      const r=panel.getBoundingClientRect();
      return e.clientX<r.left||e.clientX>r.right||e.clientY<r.top||e.clientY>r.bottom;
    };
    let backdrop=false;
    panel.onpointerdown=e=>{backdrop=outside(e)};
    panel.onclick=e=>{if(backdrop&&outside(e))panel.close()};
    save.onclick=()=>{if(original)download(original,file.name);else{panel.close();open({...file,kind:"file"})}};
    panel.showModal();
    try{
      original=await getBlob(file,active);
      const img=new Image();
      img.alt=alt;img.src=await imageSource(original,file.mime);
      await img.decode();
      if(!active())return;
      aspect(img);
      panel.style.setProperty("--picture-width",img.naturalWidth+"px");
      details.replaceChildren(img.naturalWidth+" × "+img.naturalHeight,label("span","  ·  "+size));
      details.title=details.textContent;
      zoom.disabled=false;
      img.onclick=zoom.onclick=e=>{
        const box=img.getBoundingClientRect();
        const x=e.target===img?(e.clientX-box.left)/box.width:.5;
        const y=e.target===img?(e.clientY-box.top)/box.height:.5;
        const actual=stage.classList.toggle("actual");
        zoomLabel(actual);stage.tabIndex=actual?0:-1;
        // Keep the point tapped on the photograph in view at full resolution.
        stage.scrollLeft=actual?x*img.naturalWidth-stage.clientWidth/2:0;
        stage.scrollTop=actual?y*img.naturalHeight-stage.clientHeight/2:0;
      };
      stage.replaceChildren(img);
    }catch{
      if(active())stage.replaceChildren(label("p","原图暂时无法显示，可尝试保存后查看。"));
    }finally{save.disabled=false}
  }
  async function preview(button){
    const {file,alt}=button.resource;
    const active=()=>button.isConnected&&canWrite;
    if(!active()||!view)return;
    const img=new Image();
    try{
      let src=previews.get(file.id);
      if(!src){
        const blob=await getBlob({id:file.id+"-thumb",size:file.previewSize},active);
        src=await imageSource(blob,"image/png");
        if(!active())return;
        if(previews.size>=16)previews.delete(previews.keys().next().value);
        previews.set(file.id,src);
      }
      img.alt=alt;img.src=src;
      await img.decode();
      if(!active())return;
      const atEnd=list.scrollHeight-list.clientHeight-list.scrollTop<95;
      button.replaceChildren(img);
      if(atEnd)list.scrollTop=list.scrollHeight;
    }catch{
      if(active())button.textContent="查看原图 · "+file.name;
    }
  }
  function replyResource(file,asImage,caption){
    const alt=caption||file.name;
    if(!canWrite)return document.createTextNode(alt);
    const button=document.createElement("button");
    button.type="button";
    if(asImage&&file.previewSize>0&&file.previewSize<=1048576&&/^image\/(png|jpeg|webp)$/.test(file.mime)){
      button.className="reply-picture";
      button.setAttribute("aria-label","查看原图 · "+alt);
      button.setAttribute("aria-haspopup","dialog");
      button.title=file.name;button.textContent=alt;
      button.onclick=()=>enlarge(file,alt,button.querySelector("img"));
      button.resource={file,alt};
      if(typeof IntersectionObserver==="function"){
        watch??=new IntersectionObserver(entries=>{
          for(const entry of entries)if(entry.isIntersecting){
            watch?.unobserve(entry.target);preview(entry.target);
          }
        },{root:list,rootMargin:"320px"});
        watch.observe(button);
      }else queueMicrotask(()=>preview(button));
    }else{
      button.className="reply-download";
      button.title="下载 "+file.name;
      button.append(fileTypeIcon(file.name),label("bdi",alt),label("small","下载"));
      button.onclick=async()=>{
        button.disabled=true;
        try{await open({...file,kind:"file"})}finally{button.disabled=false}
      };
    }
    return button;
  }
  function download(blob,name){
    const link=document.createElement("a"),url=URL.createObjectURL(blob);
    link.download=name;link.href=url;link.hidden=true;
    document.body.append(link);link.click();link.remove();
    setTimeout(()=>URL.revokeObjectURL(url),60000);
  }
  async function getBlob(part,active=()=>retrieving===part){
    if(part.uid){
      const blob=part.blob||await part.ready;
      if(!blob)throw Error("无法准备录音。");
      return blob;
    }
    const key=id,binding=view.binding,pieces=[];
    let offset=0;
    do{
      if(id!==key||view?.binding!==binding||!active())throw Error();
      const data=await request(key,binding,"web-media",{asset:part.id,offset});
      if(id!==key||view?.binding!==binding||!active()||data.offset!==offset||data.size!==part.size)throw Error();
      const raw=atob(data.data);
      if(raw.length!==Math.min(block,part.size-offset))throw Error();
      const bytes=new Uint8Array(raw.length);
      for(let i=0;i<bytes.length;i++)bytes[i]=raw.charCodeAt(i);
      pieces.push(new Blob([bytes]));offset+=bytes.length;
    }while(offset<part.size);
    return new Blob(pieces,{type:part.kind==="voice"?"audio/wav":"application/octet-stream"});
  }
  function updateChip(chip){
    if(!chip.dataset.audio)return;
    const current=player?.key===chip.dataset.audio;
    const glyph=current?(player.busy?"spinner":player.audio.paused?"play":"pause"):"play";
    const svg=chip.querySelector("svg");
    svg.querySelector("use").setAttribute("href","#rw-"+glyph);
    svg.classList.toggle("spinner",glyph==="spinner");
    chip.setAttribute("aria-label",(glyph==="pause"?"暂停":glyph==="spinner"?"读取":"播放")+" · "+chip.querySelector("bdi").textContent);
  }
  function redraw(){for(const chip of room.querySelectorAll("[data-audio]"))updateChip(chip)}
  function silence(){
    retrieving=null;
    if(!player)return;
    const old=player;player=null;
    old.audio.pause();old.audio.removeAttribute("src");old.audio.load();
    if(old.url)URL.revokeObjectURL(old.url);
    redraw();
  }
  async function open(part){
    if(rec||!canWrite||!view||posting||retrieving)return;
    const key=part.uid||part.id;
    if(part.kind==="voice"&&player?.key===key){
      const a=player.audio;
      if(a.paused)a.play().catch(()=>notify("无法播放，请再点一次语音条。"));else a.pause();
      return;
    }
    silence();retrieving=part;
    try{
      if(part.kind==="file"){
        const blob=await getBlob(part);
        if(retrieving!==part)return;
        download(blob,part.name);
        return;
      }
      const audio=new Audio();
      const state=player={key,local:!!part.uid,audio,busy:true};
      audio.onplay=audio.onpause=audio.onended=redraw;
      // Prime the same media element in the tap gesture while the original
      // recording is downloaded. iOS may reject a new player after an await.
      if(!part.blob){
        state.url=URL.createObjectURL(new Blob([header(400,rate),new Uint8Array(800)],{type:"audio/wav"}));
        audio.src=state.url;audio.play().catch(()=>{});
      }
      redraw();
      const blob=part.blob||await getBlob(part);
      if(retrieving!==part||state!==player)return;
      if(state.url)URL.revokeObjectURL(state.url);
      state.url=URL.createObjectURL(blob);audio.src=state.url;state.busy=false;
      audio.onerror=()=>{if(player===state){silence();notify("原音播放失败，请重试。")}};
      audio.play().catch(()=>{if(player===state){redraw();notify("语音已就绪，请轻点播放。")}});
      redraw();
    }catch(error){
      if(retrieving===part){silence();notify(problemsByError(error)||"读取失败，请检查连接后重试。")}
    }finally{if(retrieving===part)retrieving=null}
  }
  function problemsByError(err){return Object.values(problems).includes(err.message)?err.message:""}
  function bind(chip,p,editable){
    if(!p.uid&&(!p.id||!canWrite))return;
    if(editable){
      chip.dataset.part=p.uid;
      chip.contentEditable="false";
      const remove=label("button","","drop-part");
      remove.type="button";
      remove.setAttribute("aria-label","移除"+(p.kind==="voice"?"语音":p.name));
      remove.append(actionIcon("close"));
      remove.addEventListener("mousedown",e=>e.preventDefault());
      remove.addEventListener("click",e=>{e.stopPropagation();if(!rec&&!input.disabled)erase(p.uid)});
      chip.append(remove);
    }
    if(p.kind==="voice"){
      chip.dataset.audio=p.uid||p.id;
      updateChip(chip);
    }
    if(p.kind==="voice"||!editable){
      chip.tabIndex=0;
      chip.setAttribute("role","button");
      if(p.kind==="file")chip.setAttribute("aria-label","另存附件 · "+p.name);
      chip.addEventListener("click",()=>open(p));
      chip.addEventListener("keydown",e=>{
        if(e.target===chip&&(e.key==="Enter"||e.key===" ")){e.preventDefault();open(p)}
      });
    }
  }
  function retry(row,turn,current){
    if(turn.phase!=="retry")return;
    const status=label("div","语音未处理完成","voice-retry");
    if(current&&canWrite){
      const b=label("button","重试语音转录");
      b.type="button";b.dataset.turn=turn.id;
      b.addEventListener("click",()=>{
        if(b.disabled||posting||!view||rec||!canWrite)return;
        b.disabled=true;
        sync({op:"web-retry",binding:view.binding,turn:turn.id});
      });
      status.append(b);
    }
    row.append(status);
  }
  async function upload(packet,parts,current){
    silence();
    const key=id,{binding,request:nonce}=packet;
    const total=parts.reduce((n,p)=>n+(p.size||0),0);
    let done=0;
    try{
      packet.parts=parts.map(({kind,text,name,size})=>kind==="text"?{kind,text}:{kind,name,size});
      for(let i=0;i<parts.length;i++){
        const p=parts[i];
        if(p.kind==="text")continue;
        const blob=p.blob||await p.ready;
        if(!blob||blob.size!==p.size)throw Error();
        for(let offset=0;offset<blob.size||offset===0;offset+=block){
          const data=new Uint8Array(await blob.slice(offset,offset+block).arrayBuffer());
          if(!current())throw Error();
          let bytes="";
          for(let j=0;j<data.length;j+=8192)bytes+=String.fromCharCode(...data.subarray(j,j+8192));
          const ack=await request(key,binding,"web-block",{request:nonce,position:i+1,kind:p.kind,size:p.size,offset,data:btoa(bytes)});
          if(!current())throw Error();
          if(ack.received)return;
          if(ack.next!==offset+data.length)throw Error();
          done+=data.length;
          if(total>block)note.textContent=progress="上传 "+Math.floor(100*done/total)+"%";
        }
      }
    }catch(e){
      request(key,binding,"web-discard",{request:nonce}).catch(()=>{});
      throw Error(problemsByError(e)||"上传中断，草稿已保留。请检查连接后重试。");
    }finally{if(current()){progress="";note.textContent=""}}
  }
  function update(){
    const disabled=input.disabled||!!rec;
    add.disabled=mic.disabled=disabled;
    if(!box.hidden&&box.contentEditable!==String(!disabled))box.contentEditable=String(!disabled);
    if(rec)input.disabled=true;
    for(const b of box.querySelectorAll(".drop-part"))b.disabled=disabled;
    if(rec||(!box.hidden&&input.value.length>8000))send.disabled=true;
    meter.closest(".writebox").classList.toggle("recording",!!rec);
    if(progress)note.textContent=progress;
    if(issue===secureMessage){
      const secure=el("install-secure")?.querySelector("a");
      if(secure){const link=secure.cloneNode(true);link.textContent="打开 HTTPS 对话";warn.append(" ",link)}
    }
    for(const b of list.querySelectorAll("[data-turn]"))b.disabled=!!posting||!target?.group.ready||!canWrite||!view||!!rec;
    if(!canWrite){resetPreviews(true);if(player||retrieving)silence()}
    if(canWrite===false&&rec)finish(true,true);
  }
  function leave(){
    resetPreviews(true);
    if(rec)finish(true,true);
    choosing=null;progress="";silence();
  }
  return {snapshot,restore,bind,retry,upload,update,leave,box,replyResource,resetPreviews,
    hasParts:()=>!box.hidden&&local.size>0,
    clear:()=>{silence();restore(null)}};
}
const activityGlyph={read:"file",edit:"edit",search:"search",command:"shell",tool:"tool",note:"note",plan:"plan",context:"context",think:"brain"};
const activityGroup={read:"读取",edit:"修改文件",search:"搜索",command:"执行命令",tool:"调用工具"};
// Web clients only receive remote summaries for the selected call.
function createActivity(){
  const row=el("phone-progress"),toggle=el("phone-progress-toggle"),title=el("phone-headline");
  const clock=el("phone-elapsed"),steps=el("phone-steps"),latest=el("phone-latest");
  const glyph=activityGlyph,group=activityGroup;
  const expanded=new Set();
  let live=null,buttonKey="",headlineKey="",nextTitle=0,roll,following=true;

  function duration(ms){
    if(!ms)return "—";
    if(ms<100)return "< 0.1 秒";
    if(ms<60000)return Math.round(ms/100)/10+" 秒";
    return Math.floor(ms/60000)+" 分 "+Math.floor(ms/1000)%60+" 秒";
  }
  function time(ms){
    const secs=Math.floor(ms/1000),pad=n=>String(n).padStart(2,"0");
    return (secs>=3600?Math.floor(secs/3600)+":":"")+pad(Math.floor(secs/60)%60)+":"+pad(secs%60);
  }
  function headline(step,opening=false){
    const [seq,kind,status,text]=step||[];
    const failed=status==="failed";
    const name=opening?"执行中":failed?"失败 · "+text:text||(live.running?"正在处理…":"正在等待执行…");
    const key=JSON.stringify([seq,kind,failed,name]);
    if(headlineKey===key)return;
    headlineKey=key;
    const item=label("span","","step-title"),old=title.lastElementChild;
    if(kind)item.append(actionIcon(failed?"warn":glyph[kind],failed?"warning-icon":""));
    item.append(label("span",name));item.title=name;
    title.replaceChildren(item);
    if(seq&&old&&Number(old.dataset.seq)<seq&&!matchMedia("(prefers-reduced-motion: reduce)").matches){
      old.setAttribute("aria-hidden","true");
      title.prepend(old);
      old.classList.add("step-out");item.classList.add("step-in");
      old.addEventListener("animationend",()=>old.remove(),{once:true});
    }
    if(seq)item.dataset.seq=seq;
  }
  function advance(){
    clearTimeout(roll);
    if(!live||!steps.hidden)return;
    // Like the desktop strip, catch up in order without replaying a long burst.
    const {rows,total}=live;
    const now=performance.now();
    if(live.seq===null)live.seq=total;
    else if(live.seq<total&&now>=nextTitle){
      live.seq=Math.max(live.seq+1,total-3);
      nextTitle=now+480;
    }
    headline(rows.find(s=>s[0]===live.seq)||rows.at(-1));
    if(live.seq<total)roll=setTimeout(advance,Math.max(1,nextTitle-now));
  }
  function track(){
    following=steps.scrollHeight-steps.clientHeight-steps.scrollTop<6;
    latest.hidden=steps.hidden||following;
  }
  function bottom(){
    steps.scrollTop=steps.scrollHeight;
    track();
  }
  // Keep whole rows above the editor when the software keyboard, the draft
  // or the voice recorder changes the available height.
  const compose=activity.closest(".compose");
  function fit(){
    if(steps.hidden||!steps.firstElementChild)return;
    const free=compose.parentElement.clientHeight-compose.offsetHeight+steps.offsetHeight;
    const height=steps.firstElementChild.offsetHeight;
    if(!height)return;
    const reserve=handset?48:room.querySelector(".room-head").offsetHeight+32;
    steps.style.maxHeight=Math.max(1,Math.min(5,Math.floor((free-reserve)/height)))*height+"px";
    if(following)bottom();
  }
  if(typeof ResizeObserver!=="undefined"){
    const observer=new ResizeObserver(fit);
    observer.observe(compose);
    observer.observe(compose.parentElement);
  }
  latest.addEventListener("click",bottom);
  steps.addEventListener("scroll",track,{passive:true});
  function entry([,kind,status,text,start,ms],inset=false){
    const failed=status==="failed",stopped=status==="stopped";
    const name=(failed?"失败 · ":stopped?"已停止 · ":"")+text;
    const line=label("div","","step-row "+status+(inset?" nested":""));
    line.title=name;
    line.append(actionIcon(failed?"warn":stopped?"close":glyph[kind]),label("span",name,"step-name"),
      label("span",duration(ms??live.elapsed-start),"step-duration"));
    if(status==="running"){
      line.dataset.start=start;
      line.append(actionIcon("spinner","spinner"));
    }
    return line;
  }
  function details(anchor){
    const {rows,total}=live,frag=document.createDocumentFragment();
    const top=steps.scrollTop,focus=document.activeElement?.dataset.group;
    if(total>rows.length)frag.append(label("div","较早的活动已省略","step-row omitted"));
    if(!rows.length)frag.append(label("div","正在处理…","step-row"));
    for(let i=0;i<rows.length;){
      const [seq,kind,status]=rows[i],start=i++;
      if(status==="done"&&group[kind]){
        while(i<rows.length&&rows[i][1]===kind&&rows[i][2]==="done")i++;
      }
      if(i-start===1){frag.append(entry(rows[start]));continue}
      const opened=expanded.has(seq),children=rows.slice(start,i);
      const button=label("button","","step-row");
      button.type="button";button.dataset.group=String(seq);
      button.setAttribute("aria-expanded",String(opened));
      button.append(actionIcon(glyph[kind]),label("span",group[kind]+" "+children.length+" 次","step-name"),
        actionIcon(opened?"chevron-down":"chevron-right","step-arrow"),
        label("span",duration(children.reduce((sum,s)=>sum+s[5],0)),"step-duration"));
      frag.append(button);
      if(opened)for(const step of children)frag.append(entry(step,true));
    }
    steps.replaceChildren(frag);
    fit();
    const button=n=>steps.querySelector(''[data-group="''+n+''"]'');
    if(focus)button(focus)?.focus({preventScroll:true});
    if(anchor)steps.scrollTop=button(anchor).offsetTop;
    else steps.scrollTop=following?steps.scrollHeight:top;
    track();
  }
  steps.addEventListener("click",e=>{
    const button=e.target.closest("[data-group]");
    if(!button||!live)return;
    const seq=Number(button.dataset.group);
    if(!expanded.delete(seq))expanded.add(seq);
    keepBottom(()=>details(seq));
  });
  function fold(){
    steps.hidden=latest.hidden=true;
    steps.replaceChildren();expanded.clear();following=true;
    toggle.setAttribute("aria-expanded","false");
    row.classList.remove("expanded");
  }
  function collapse(){
    if(steps.hidden)return;
    keepBottom(()=>{fold();live.seq=live.total;advance()});
  }
  toggle.addEventListener("click",()=>{
    if(!live?.received)return;
    if(!steps.hidden){collapse();return}
    if(!queue.hidden)expandQueue(false);
    keepBottom(()=>{
      clearTimeout(roll);
      steps.hidden=false;row.classList.add("expanded");
      toggle.setAttribute("aria-expanded","true");
      headline(null,true);details();
    });
  });

  // A concurrent desktop may need a longer suffix. Replace that suffix in full,
  // including operations which were running when the previous frame arrived.
  function merge(w,frame){
    const {after,total,elapsed,rows}=frame;
    const number=n=>Number.isInteger(n)&&n>=0&&n<=0xffffffff;
    if(!number(after)||after>w.after||!number(total)||total<w.total||!number(elapsed)||elapsed<w.elapsed||
        !Array.isArray(rows)||rows.length>512)return false;
    let last=after;
    for(const step of rows){
      if(!Array.isArray(step)||step.length!==6)return false;
      const [seq,kind,status,text,start,ms]=step;
      if(!number(seq)||seq<=last||!Object.hasOwn(glyph,kind)||!["done","running","failed","stopped"].includes(status)||
          typeof text!=="string"||!text||text.length>200||kind==="note"&&text!=="更新进度"||
          !number(start)||start>elapsed||(status==="running"?ms!==null:!number(ms)))return false;
      last=seq;
    }
    if(last!==total)return false;
    const merged=w.rows.filter(s=>s[0]<=after).concat(rows).slice(-512);
    // Heartbeats usually change only elapsed time. Keep the visible rows,
    // including any group being touched or read, in place between changes.
    const changed=w.total!==total||w.rows.length!==merged.length||merged.some((step,i)=>
      step!==w.rows[i]&&step.some((value,j)=>value!==w.rows[i][j]));
    const running=merged.find(s=>s[2]==="running");
    w.after=running?running[0]-1:total;
    w.total=total;w.elapsed=elapsed;w.rows=merged;w.changed=changed;
    for(const seq of expanded)if(seq<merged[0]?.[0])expanded.delete(seq);
    return true;
  }
  async function read(w){
    const ac=w.request=new AbortController(),timeout=setTimeout(()=>ac.abort(),3500);
    let ok=false;
    try{
      const {session,binding,call,stream,after}=w;
      const response=await sessionFetch({method:"POST",cache:"no-store",signal:ac.signal,
        headers:{"X-Rewire":"node-sessions","X-Rewire-View":"chat-controls-v1","X-Rewire-Session":session,"Content-Type":"application/json"},
        body:JSON.stringify({op:"web-activity",binding,call,stream,after})});
      const data=await response.json();
      if(live!==w||!response.ok||!data.ok||data.stream!==stream||!merge(w,data.frame))return;
      ok=w.received=true;
      toggle.disabled=false;clock.hidden=false;
      clock.textContent=time(w.elapsed);
      if(steps.hidden)advance();
      else if(w.changed)keepBottom(()=>{track();details()});
      else for(const line of steps.querySelectorAll("[data-start]")){
        line.querySelector(".step-duration").textContent=duration(w.elapsed-Number(line.dataset.start));
      }
    }catch{
      // Activity is optional. The normal chat poll, queue and editor remain usable.
    }finally{
      clearTimeout(timeout);
      if(live===w){
        if(!ok&&w.received){
          keepBottom(fold);clearTimeout(roll);
          w.received=false;toggle.disabled=clock.hidden=true;headline();
        }
        w.timer=setTimeout(()=>read(w),ok?100:900);
      }
    }
  }
  function clear(){
    if(!live)return;
    clearTimeout(roll);clearTimeout(live.timer);
    live.request?.abort();live=null;
    fold();activity.hidden=true;clock.hidden=toggle.disabled=true;
    row.querySelector(".phone-cancel")?.remove();
    buttonKey=headlineKey="";nextTitle=0;title.replaceChildren();
  }
  function update(){
    const c=view?.control,call=c?.currentCall;
    if(document.hidden||room.classList.contains("choosing")||room.classList.contains("viewing-host")||!target?.group.ready||!c?.online||c.paused||
        !call||!["connecting","opening","running"].includes(call.state))return clear();
    const running=call.state==="running",stream=running&&canWrite&&view.activityStream;
    if(!live||live.session!==id||live.binding!==view.binding||live.call!==call.id||live.stream!==stream||live.running!==running){
      clear();
      live={session:id,binding:view.binding,call:call.id,running,stream,rows:[],after:0,total:0,seq:null,elapsed:0};
      activity.hidden=false;toggle.disabled=true;headline();
      if(stream)read(live);
    }
    if(!handset&&!live.received&&Number.isFinite(call.at)){
      clock.hidden=false;
      clock.textContent=time(Math.max(0,Date.now()-call.at*1000));
    }
    const key=JSON.stringify([canWrite,call.canCancel,c.version,posting]);
    if(key!==buttonKey){
      buttonKey=key;
      row.querySelector(".phone-cancel")?.remove();
      const cancel=cancelButton(call);
      if(cancel)row.append(cancel);
    }
  }
  return {update,clear,collapse,fit};
}
// The relay delivers individual events. Pair only matching steps in one
// execution, in start order, without changing the event cursors.
function journalSteps(events){
  const steps=[],active=new Map();
  for(const r of events){
    const step=r.details?.step;
    if(r.kind==="gap"||r.kind==="paused"||r.kind==="end")active.clear();
    const key=r.run&&step>0&&Number.isSafeInteger(step)&&Object.hasOwn(activityGlyph,r.kind)
      ?JSON.stringify([r.run,r.kind,step]):null;
    const first=key&&active.get(key);
    if(first&&r.status!=="running"){
      first.end=r;
      active.delete(key);
    }else{
      const item={start:r,end:r};
      if(key&&r.status==="running")active.set(key,item);
      steps.push(item);
    }
  }
  return steps;
}
function journalTitle(r){
  let text=r.text;
  const ms=r.details?.durationMs;
  // Strip only the relay''s exact suffix. The source event remains available.
  if(Number.isSafeInteger(ms)&&text.endsWith(" · "+ms+" ms"))text=text.slice(0,-(" · "+ms+" ms").length);
  const state={running:"开始",done:"完成",failed:"失败",stopped:"中断"}[r.status];
  if((r.details?.step>0||r.kind==="end")&&r.kind!=="note"&&state&&text.endsWith(" · "+state))
    text=text.slice(0,-(" · "+state).length);
  return text||r.text;
}
function journalDuration(ms){
  if(!Number.isSafeInteger(ms)||ms<0)return "";
  if(ms<1000)return ms+" ms";
  if(ms<60000)return Math.round(ms/100)/10+" 秒";
  return Math.floor(ms/60000)+" 分 "+Math.floor(ms/1000)%60+" 秒";
}
function timelineFragment(records,old,moreRecent){
  const fragment=document.createDocumentFragment();
  const time=new Intl.DateTimeFormat("zh-CN",{hour:"2-digit",minute:"2-digit",second:"2-digit",hour12:false});
  const date=new Intl.DateTimeFormat("zh-CN",{year:"numeric",month:"2-digit",day:"2-digit"});
  const glyph={...activityGlyph,request:"chat",lease:"executor",started:"play",result:"check",end:"stop",
    paused:"pause",gap:"warn",transport:"pulse",rowboat:"chat",final:"chat"};
  const tail=records.at(-1);
  // Keep disclosures open across page boundaries. In a long run a page
  // can change both ends of a group, leaving only its inner steps in common.
  const previous=new Map();
  for(const d of old.querySelectorAll("details")){
    previous.set(d.dataset.key,d.open);
    previous.set(d.dataset.edge,d.open);
    if(d.classList.contains("trace-step")){
      const section=d.closest(".trace-call"),group=d.closest(".trace-batch");
      for(const key of [d.dataset.key,d.dataset.edge]){
        const seq=key.slice("step".length);
        if(section)previous.set("call"+seq,section.open);
        if(group)previous.set("batch"+seq,group.open);
      }
    }
  }
  function fold(kind,first,last,expanded=false){
    const d=document.createElement("details"),summary=document.createElement("summary");
    d.className="trace-"+kind;
    d.dataset.key=kind+first;
    d.dataset.edge=kind+last;
    d.open=previous.get(d.dataset.key)??previous.get(d.dataset.edge)??expanded;
    summary.dataset.pin=d.dataset.key;
    summary.dataset.edge=d.dataset.edge;
    d.append(summary);
    return d;
  }
  function stamp(r){
    const t=label("time",time.format(r.at));
    t.title=date.format(r.at)+" "+t.textContent+" · #"+r.seq;
    t.dateTime=new Date(r.at).toISOString();
    return t;
  }
  function raw(r){
    const item=label("div","","trace-raw");
    item.dataset.pin="raw"+r.seq;
    item.append(label("span","#"+r.seq,"trace-index"),stamp(r),label("span",r.text,"trace-original"));
    return item;
  }
  function operation({start,end}){
    const d=fold("step",start.seq,end.seq),line=d.firstElementChild;
    const failed=end.status==="failed"||end.kind==="gap",stopped=end.status==="stopped";
    const running=end.status==="running"&&end.details?.step>0;
    const live=running&&!moreRecent&&tail.run===end.run&&!["gap","end","paused"].includes(tail.kind);
    const name=journalTitle(end);
    line.dataset.seq=start.seq;
    line.dataset.kind=end.kind;
    line.dataset.state=failed?"failed":stopped?"stopped":live?"running":"done";
    line.append(actionIcon(glyph[end.kind]||"info","trace-icon"),label("span",name,"trace-name"));
    if(failed||stopped||running){
      const state=failed?(end.kind==="gap"?"缺失":"失败"):stopped?"已停止":live?"进行中":"开始";
      const badge=label("span","","trace-state");
      if(live||failed)badge.append(actionIcon(live?"spinner":"warn",live?"spinner":""));
      badge.append(state);
      line.append(badge);
    }
    const duration=journalDuration(end.details?.durationMs);
    if(duration)line.append(label("span",duration,"trace-duration"));
    line.append(stamp(start));
    line.title=name+" · #"+start.seq+(end===start?"":" → #"+end.seq);
    const log=label("div","","trace-log");
    if(end.details?.step>0)log.append(label("div","步骤 "+end.details.step,"trace-meta"));
    log.append(raw(start));
    if(end!==start)log.append(raw(end));
    d.append(log);
    return d;
  }
  function batch(steps){
    const first=steps[0].start,last=steps.at(-1).start;
    const expanded=steps.some(s=>previous.get("step"+s.start.seq)||previous.get("step"+s.end.seq));
    const d=fold("batch",first.seq,last.seq,expanded),line=d.firstElementChild;
    const title=journalTitle(steps[0].end);
    const same=steps.every(s=>journalTitle(s.end)===title);
    line.dataset.kind=first.kind;
    line.append(actionIcon(activityGlyph[first.kind],"trace-icon"),
      label("span",same?title:activityGroup[first.kind],"trace-name"),
      label("span",steps.length+" 次","trace-total"),actionIcon("chevron-right","trace-arrow"));
    if(steps.every(s=>Number.isSafeInteger(s.end.details?.durationMs))){
      const ms=steps.reduce((total,s)=>total+s.end.details.durationMs,0);
      const duration=label("span",journalDuration(ms),"trace-duration");
      duration.title="各步骤合计耗时";
      line.append(duration);
    }
    line.append(stamp(first));
    const body=label("div","","trace-children");
    for(const step of steps)body.append(operation(step));
    d.append(body);
    return d;
  }
  for(let i=0;i<records.length;){
    const start=i,first=records[i++];
    while(i<records.length&&records[i].call===first.call)i++;
    const steps=journalSteps(records.slice(start,i));
    let parent=fragment;
    if(first.call){
      const section=fold("call",first.seq,records[i-1].seq,true);
      const header=section.firstElementChild;
      const code=label("code",first.call);
      code.title=first.call;
      header.append(actionIcon("chevron-right","trace-arrow"),label("span","调用"),code,label("time",date.format(first.at)));
      fragment.append(section);
      parent=section;
    }
    for(let j=0;j<steps.length;){
      const start=j,step=steps[j++],r=step.end;
      if(r.status==="done"&&Object.hasOwn(activityGroup,r.kind)&&!r.text.startsWith("延迟补传 · ")){
        while(j<steps.length&&steps[j].end.status==="done"&&steps[j].end.run===r.run&&
              steps[j].end.kind===r.kind&&!steps[j].end.text.startsWith("延迟补传 · "))j++;
      }
      parent.append(j-start===1?operation(step):batch(steps.slice(start,j)));
    }
  }
  return fragment;
}

// The stable session id owns the cursor. A lease, executor or context change
// starts a new group in the same log without discarding previous groups.
function createJournal(){
  const dialog=el("journal-dialog"),rows=el("journal-rows"),status=el("journal-status");
  const latest=el("journal-latest");
  const buttons=[el("show-journal"),el("phone-journal")];
  const tabs=el("journal-views"),pane=el("journal-pane"),heading=el("queue-title");
  const all=el("journal-all"),messages=el("journal-activity"),calls=el("journal-queue");
  const shortcut=el("show-journal"),handle=el("hide-calls"),badge=el("call-count");
  let docked=false,selected=messages,session="";
  const kinds=new Set(["request","resume","note","final","paused","context","gap","result","lease"]);
  let activity=false,hasEarlier=false,hasLater=false,previousTop=0,ready=false;
  const clock=new Intl.DateTimeFormat("zh-CN",{month:"2-digit",day:"2-digit",hour:"2-digit",
    minute:"2-digit",second:"2-digit",hour12:false});
  let owner="",generation=0,timer,request,records=[],following=true,loading=false;
  function stop(){
    generation++;
    clearTimeout(timer);
    request?.abort();
    request=null;
    loading=false;
  }
  function close(){
    stop();
    owner="";
    records=[];
    rows.replaceChildren();
    ready=false;latest.hidden=true;hint("");
    if(dialog.open)dialog.close();
  }
  // The desktop drawer and phone dialog share a single scrolling reader.
  // A read-only device keeps the original queue alone.
  function dock(enabled){
    close();
    docked=enabled;
    selected=messages;
    queue.classList.toggle("with-history",docked);
    heading.hidden=docked;
    calls.hidden=!docked;
    queueRows.hidden=false;
    pane.hidden=false;
    queue.setAttribute("aria-label",docked?"会话详情":"当前调用与等待队列");
    handle.dataset.tip=docked?"收起会话详情":"收起调用队列";
    handle.setAttribute("aria-label",handle.dataset.tip);
    if(docked){
      tabs.prepend(messages);
      calls.append(badge);
      queueRows.before(tabs,pane);
      queueRows.setAttribute("role","tabpanel");
      queueRows.setAttribute("aria-labelledby",calls.id);
      shortcut.removeAttribute("aria-haspopup");
      shortcut.setAttribute("aria-controls",queue.id);
    }else{
      heading.append(badge);
      tabs.prepend(all);
      dialog.append(tabs,pane);
      queueRows.removeAttribute("role");
      queueRows.removeAttribute("aria-labelledby");
      shortcut.setAttribute("aria-haspopup","dialog");
      shortcut.setAttribute("aria-controls",dialog.id);
    }
    expandQueue(!queue.hidden);
  }
  function update(){
    const enabled=!!(canWrite&&id&&view?.id===id);
    buttons.forEach(b=>b.hidden=!enabled);
    if(owner&&(!enabled||owner!==id))close();
    if(session!==id){session=id;selected=messages}
    const inline=!!(enabled&&!handset&&view.control&&!isArchived());
    if(inline!==docked)dock(inline);
  }
  function drawer(open,tab){
    if(open)select(tab||selected);
    else close();
  }
  const pageSize=60,limit=8*pageSize;
  const gap=()=>Math.max(0,rows.scrollHeight-rows.clientHeight-rows.scrollTop);
  const atBottom=()=>gap()<=2;
  const visible=()=>!!(owner&&owner===id&&view?.id===id&&canWrite&&
    (docked?!queue.hidden&&!pane.hidden:dialog.open));
  function hint(text){
    status.hidden=!text;
    if(status.textContent!==text)status.textContent=text;
    status.classList.toggle("empty",!records.length);
  }
  function refreshJump(){
    latest.hidden=!records.length||following||(!hasLater&&gap()<Math.max(72,rows.clientHeight*.8));
  }
  function bottom(){
    rows.scrollTop=rows.scrollHeight;
    previousTop=rows.scrollTop;
  }
  function messagesFragment(data){
    const fragment=document.createDocumentFragment();
    for(const r of data){
      const item=label("div","","journal-message"),stamp=label("time",clock.format(r.at));
      item.dataset.seq=String(r.seq);
      item.dataset.pin="message"+r.seq;
      item.dataset.kind=r.kind;
      item.dataset.state=r.kind==="gap"?"gap":r.status;
      stamp.title="序号 "+r.seq;
      item.append(label("span",r.kind==="request"?"收到请求 "+r.call:r.text),stamp);
      fragment.append(item);
    }
    return fragment;
  }
  // Use a visible row rather than the scroll height delta. A page can
  // finish an existing step, extend a group, or evict rows at the far end.
  function anchor(){
    const box=rows.getBoundingClientRect(),keep=[];
    for(const el of rows.querySelectorAll("[data-pin]")){
      const rect=el.getBoundingClientRect();
      if(!rect.height||rect.bottom<=box.top)continue;
      if(rect.top>=box.bottom)break;
      keep.push({key:el.dataset.pin,edge:el.dataset.edge,offset:rect.top-box.top});
    }
    // A call header or batch can move to the start of an earlier page.
    // Prefer a visible event within it over the header itself.
    return keep.sort((a,b)=>Number(/^(call|batch)/.test(a.key))-Number(/^(call|batch)/.test(b.key)));
  }
  function restore(keep,fallback){
    const y=rows.getBoundingClientRect().top;
    const nodes=new Map();
    for(const el of rows.querySelectorAll("[data-pin]")){
      nodes.set(el.dataset.pin,el);
      if(el.dataset.edge)nodes.set(el.dataset.edge,el);
    }
    for(const {key,edge,offset} of keep){
      const el=nodes.get(key)||nodes.get(edge);
      if(el&&el.getClientRects().length){
        rows.scrollTop+=el.getBoundingClientRect().top-y-offset;
        return;
      }
    }
    rows.scrollTop=fallback;
  }
  function render(page,mode){
    const older=mode==="older",fresh=mode==="latest",list=page.rows;
    let next=records,earlier=hasEarlier,later=hasLater;
    if(fresh||older){
      next=older?list.concat(records):list;
      earlier=activity?page.more:next[0]?.seq>1;
      later=!fresh&&(hasLater||next.length>limit);
      next=next.slice(0,limit);
    }else{
      next=records.concat(list);
      if(next.length>limit){earlier=true;next=next.slice(-limit)}
      later=activity?page.more:list.length===pageSize;
    }
    if(fresh||list.length||later!==hasLater){
      const pin=fresh||following,top=rows.scrollTop,height=rows.scrollHeight;
      const keep=pin?null:anchor();
      const focus=rows.contains(document.activeElement)?document.activeElement.dataset.pin:null;
      const content=activity?messagesFragment(next):timelineFragment(next,rows,later);
      rows.replaceChildren(content);
      if(focus)rows.querySelector(''[data-pin="''+focus+''"]'')?.focus({preventScroll:true});
      if(pin)bottom();
      else restore(keep,top+(older?rows.scrollHeight-height:0));
      previousTop=rows.scrollTop;
    }
    records=next;hasEarlier=earlier;hasLater=later;ready=true;
    if(!following&&atBottom()&&!hasLater)following=true;
    hint(page.pending?"等待节点补传":records.length?"":activity?"还没有活动消息":"暂无记录");
    refreshJump();
  }
  function validate(page,after,before){
    if(!page?.ok||page.id!==owner||!Array.isArray(page.rows)||page.rows.length>pageSize)throw Error();
    if(activity?page.projection!=="activity"||typeof page.more!=="boolean":page.projection!=null)throw Error();
    let tail=after;
    for(const r of page.rows){
      if(!Number.isSafeInteger(r.seq)||r.seq<=tail||before&&r.seq>=before||
        !Number.isFinite(r.at)||Math.abs(r.at)>8640000000000000||typeof r.text!=="string")throw Error();
      if(activity?!kinds.has(r.kind):tail&&r.seq!==tail+1)throw Error();
      tail=r.seq;
    }
    if(!page.rows.length&&(before||page.more)||before&&!activity&&tail+1!==before)throw Error();
  }
  async function load(mode){
    if(!visible()||loading)return;
    const seq=++generation;
    clearTimeout(timer);
    const after=mode==="follow"||mode==="later"?records.at(-1)?.seq||0:0;
    const before=mode==="older"?records[0]?.seq||0:0;
    const ac=request=new AbortController(),timeout=setTimeout(()=>ac.abort(),5000);
    loading=mode;
    let retry=false;
    try{
      const response=await sessionFetch({cache:"no-store",method:"POST",signal:ac.signal,
        headers:{"X-Rewire":"node-sessions","X-Rewire-View":"chat-controls-v1","X-Rewire-Session":owner,
          "Content-Type":"application/json"},body:JSON.stringify({op:"web-journal",after,before,
            ...(activity?{projection:"activity"}:{}),...(mode==="follow"&&!after?{follow:true}:{})})});
      if(seq!==generation||!visible())return;
      if(response.status===403){deny();return}
      const page=await response.json();
      if(seq!==generation||!visible())return;
      if(page?.reason==="restricted"){deny();return}
      if(!response.ok)throw Error();
      validate(page,after,before);
      // A scroll can race the network callback before its scroll event runs.
      if(mode==="follow"&&!atBottom()){following=false;refreshJump();return}
      render(page,mode);
    }catch{
      if(seq===generation){
        retry=true;
        hint("连接中断，正在重试…");
      }
    }finally{
      clearTimeout(timeout);
      if(seq===generation){
        loading=false;request=null;
        if(retry)timer=setTimeout(()=>load(mode),1400);
        else if(following){
          // A compact group can occupy one line for a whole page of tools.
          if(hasEarlier&&!hasLater&&records.length<limit&&rows.scrollHeight<=rows.clientHeight+2)
            timer=setTimeout(()=>load("older"),0);
          else timer=setTimeout(()=>load("follow"),hasLater?0:750);
        }
      }
    }
  }
  function resume(){
    if(!visible()||!ready)return;
    stop();
    following=true;
    bottom();
    refreshJump();
    load("follow");
  }
  function track(){
    if(!visible()||!ready)return;
    const y=rows.scrollTop,up=y<previousTop;
    previousTop=y;
    if(atBottom()){
      if(!following)resume();
      return;
    }
    if(following){stop();following=false}
    refreshJump();
    const near=Math.min(96,rows.clientHeight*.35);
    if(up&&y<=near&&hasEarlier){
      if(loading==="later")stop();
      load("older");
    }else if(!up&&gap()<=near&&hasLater){
      if(loading==="older")stop();
      load("later");
    }
  }
  rows.addEventListener("scroll",track,{passive:true});
  // A collapsed page can fit in the viewport and have no native scroll range.
  function edge(direction){
    if(!visible()||!ready)return;
    if(direction>0&&atBottom()&&!following){resume();return}
    if(rows.scrollTop>1||direction>=0||!hasEarlier||loading==="older")return;
    stop();following=false;
    load("older");
  }
  rows.addEventListener("wheel",e=>edge(e.deltaY),{passive:true});
  let touch;
  rows.addEventListener("touchstart",e=>{touch=e.touches[0]?.clientY},{passive:true});
  rows.addEventListener("touchmove",e=>{
    const delta=touch-e.touches[0]?.clientY;
    if(touch!=null&&Math.abs(delta)>10){edge(delta);touch=null}
  },{passive:true});
  rows.addEventListener("keydown",e=>{
    if(["Home","PageUp","ArrowUp"].includes(e.key))edge(-1);
    if(["End","PageDown","ArrowDown"].includes(e.key))edge(1);
  });
  rows.addEventListener("click",e=>{
    const summary=e.target.closest("summary");
    if(!summary)return;
    requestAnimationFrame(()=>{
      if(!visible()||!rows.contains(summary))return;
      const box=rows.getBoundingClientRect(),d=summary.parentElement;
      if(d.open){
        const dy=Math.min(d.getBoundingClientRect().bottom-box.bottom,summary.getBoundingClientRect().top-box.top);
        if(dy>0)rows.scrollTop+=dy;
      }
      track();
    });
  });
  if(typeof ResizeObserver!=="undefined"){
    new ResizeObserver(()=>{
      if(!visible()||!ready||!rows.clientHeight)return;
      if(following)bottom();
      else track();
    }).observe(rows);
  }
  latest.addEventListener("click",()=>{
    if(!visible())return;
    rows.focus({preventScroll:true});
    if(!hasLater){resume();return}
    stop();following=true;
    refreshJump();
    load("latest");
  });
  function deny(){
    if(docked)expandQueue(false);
    else close();
  }
  function select(tab){
    if(tab.hidden||!canWrite||!id||view?.id!==id)return;
    if(tab===selected&&owner===id)return;
    selected=tab;
    for(const button of tabs.children){
      button.setAttribute("aria-selected",String(button===tab));
      button.tabIndex=button===tab?0:-1;
    }
    if(docked)queueRows.hidden=tab!==calls;
    pane.hidden=tab===calls;
    if(tab===calls){
      close();
      drawQueue();
      return;
    }
    stop();
    owner=id;
    activity=tab===messages;
    pane.setAttribute("aria-labelledby",tab.id);
    rows.setAttribute("aria-label",activity?"活动消息":"时间线记录");
    records=[];following=true;hasEarlier=false;hasLater=false;
    ready=false;previousTop=0;latest.hidden=true;
    rows.replaceChildren();
    hint("正在读取…");
    load("latest");
  }
  function open(){
    if(!canWrite||!id||view?.id!==id)return;
    if(docked){
      expandQueue(true,all);
      all.focus({preventScroll:true});
      return;
    }
    el("journal-session").textContent=title.textContent;
    dialog.showModal();
    select(all);
  }
  for(const tab of tabs.children)tab.addEventListener("click",()=>select(tab));
  tabs.addEventListener("keydown",event=>{
    const visible=Array.from(tabs.children).filter(b=>!b.hidden);
    const index=visible.indexOf(event.target),n=visible.length;
    if(index<0)return;
    const next={ArrowLeft:(index+n-1)%n,ArrowRight:(index+1)%n,Home:0,End:n-1}[event.key];
    if(next===undefined)return;
    event.preventDefault();
    select(visible[next]);
    visible[next].focus({preventScroll:true});
  });
  for(const button of buttons)button.addEventListener("click",open);
  el("journal-close").addEventListener("click",close);
  dialog.addEventListener("close",()=>{if(!docked&&!dialog.open)close()});
  onBackdrop(dialog,close);
  return {update,drawer};
}
// Host reads are independent of chat selection, drafts and the call queue.
function createHostPage(){
  const sheet=el("host-dialog"),body=el("host-body"),state=el("host-state"),version=el("host-version");
  const note=el("host-note"),resources=el("host-resources");
  const charts=el("host-charts"),disks=el("host-disks"),quota=el("host-quota");
  const links=[el("phone-host-open"),el("sheet-host-open")];
  let page=null;
  const chat=room.querySelector(".conversation");
  if(!handset){
    // Desktop uses an in-place page. Keep the picker usable and the chat mounted.
    chat.append(sheet);
    el("host-foot").hidden=false;
    sheet.querySelector(".sheet-head").append(sheet.querySelector(".host-identity"));
    el("host-back").addEventListener("click",close);
  }
  function selectHost(){
    if(handset)return;
    for(const link of picker.querySelectorAll("[data-owner],[data-host]")){
      if((link.dataset.owner||link.dataset.host)===page?.id)link.setAttribute("aria-current","page");
      else link.removeAttribute("aria-current");
    }
  }
  function switchPage(active){
    room.classList.toggle("viewing-host",active);
    for(const node of chat.children)if(node!==sheet)node.inert=active;
    selectHost();
    progress.update();
  }

  function capacity([used,total]){
    const unit=total>=2**40?["TB",2**40]:total>=2**30?["GB",2**30]:["MB",2**20];
    const fmt=n=>n>0&&n/unit[1]<.05?"<0.1":String(Number((n/unit[1]).toFixed(1)));
    return fmt(used)+" / "+fmt(total)+" "+unit[0];
  }
  function row(...items){
    const line=label("div","","host-row");
    line.append(...items);
    return line;
  }
  function bar(percent){
    const track=label("div","","host-bar"),fill=label("span","");
    track.setAttribute("aria-hidden","true");
    if(percent>0)fill.style.minWidth="2px";
    fill.style.width=percent+"%";track.append(fill);
    return track;
  }
  function disk(name,usage){
    const block=document.createElement("div"),line=row(label("span",name));
    block.append(line);
    if(!usage?.[1]){
      line.append(label("span",usage&&name==="交换区"?"未启用":"暂不可用","host-detail"));
    }else{
      const pct=100*usage[0]/usage[1];
      line.append(label("span",capacity(usage)),label("strong",Math.round(pct)+"%"));
      block.append(bar(pct));
    }
    return block;
  }
  function chart(name,values,space){
    const latest=values.at(-1),figure=latest==null?"—":latest+"%";
    const block=document.createElement("div");
    block.append(row(label("strong",name),label("strong",figure)));
    const svg=document.createElementNS("http://www.w3.org/2000/svg","svg");
    svg.setAttribute("class","art");svg.setAttribute("viewBox","0 0 188 98");
    svg.setAttribute("preserveAspectRatio","none");svg.setAttribute("aria-hidden","true");
    function draw(tag,attrs){
      const item=document.createElementNS(svg.namespaceURI,tag);
      for(const [key,value] of Object.entries(attrs))item.setAttribute(key,value);
      svg.append(item);
    }
    for(let i=0;i<=4;i++)draw("path",{d:"M4 "+(4+i*22.5)+"H184",stroke:"var(--edge)",
      "stroke-dasharray":i===4?"none":"3 3","vector-effect":"non-scaling-stroke"});
    // Match the desktop''s 31 right-aligned samples. Missing values split the curve.
    let segment=[];
    values.forEach((value,i)=>{
      if(value==null)return;
      const x=184-6*(values.length-1-i),y=94-.9*value;
      segment.push([x,y]);
      if(values[i+1]!=null)return;
      if(segment.length>1){
        const path="M"+segment.join("L");
        draw("path",{d:path+"V94H"+segment[0][0]+"Z",fill:"currentColor",opacity:.11});
        draw("path",{d:path,fill:"none",stroke:"currentColor","stroke-width":1.6,
          "stroke-linejoin":"round","vector-effect":"non-scaling-stroke"});
      }
      draw("circle",{cx:x,cy:y,r:i===values.length-1?3:1.5,fill:"currentColor"});
      segment=[];
    });
    block.append(svg);
    if(space?.[1]){
      const size=label("span",capacity(space),"host-detail");
      if(handset)block.append(size);else block.firstChild.lastChild.before(size);
    }
    return block;
  }
  function time(seconds,date=false){
    const d=new Date(seconds*1000),pad=n=>String(n).padStart(2,"0");
    return (date?pad(d.getMonth()+1)+" 月 "+pad(d.getDate())+" 日 ":"")+pad(d.getHours())+":"+pad(d.getMinutes());
  }
  function allowance(q){
    const title=row(label("strong","Codex 周额度"));
    if(q.tag)title.append(label("span","账号 "+q.tag,"host-detail"));
    if(q.remaining==null){
      const info={loading:"正在读取额度…",loggedout:"Codex 尚未登录",other:"当前登录方式未提供周额度",chatgpt:"当前账号未提供周额度"};
      quota.replaceChildren(title,label("span",info[q.state]||"暂时无法读取额度"));
      return;
    }
    title.append(label("strong","剩余 "+q.remaining+"%"));
    const reset=q.reset==null?"重置时间未提供":time(q.reset,true)+" 重置";
    const updated=q.updated==null?"":time(q.updated);
    const detail=q.state==="stale"?"刷新失败"+(updated?" · "+updated+" 的数据":""):updated&&updated+" 更新";
    const line=row(label("span",reset),label("span",detail));
    line.classList.add("host-detail");
    quota.replaceChildren(title,bar(q.remaining),line);
  }
  function render(frame,agentVersion){
    const {os,history,memory,swap,volumes}=frame;
    if(!["linux","windows"].includes(os)||!history.length||history.length>31||volumes.length>10)throw Error();
    const scroll=body.scrollTop;
    charts.replaceChildren(chart("CPU",history.map(p=>p[0])),chart("内存",history.map(p=>p[1]),memory));
    const list=[];
    if(!volumes.some(v=>v[0]==="system"))list.push(disk("系统盘"));
    if(os==="linux")list.push(disk("交换区",swap));
    let n=0;
    for(const [role,space] of volumes)
      list.push(disk(role==="system"?"系统盘":role==="work"?"工作区磁盘":"数据盘 "+(++n),space));
    disks.replaceChildren(...list);
    allowance(frame.quota);
    const system=os==="linux"?"Linux":"Windows";
    version.textContent=system+" · "+(agentVersion?"代理 v"+agentVersion:"代理版本未知");
    state.toggleAttribute("data-online",true);
    if(state.textContent!=="在线")state.textContent="在线";
    note.hidden=true;resources.hidden=false;
    body.scrollTop=scroll;
  }
  function message(status,text,agentVersion){
    state.removeAttribute("data-online");
    if(state.textContent!==status)state.textContent=status;
    version.textContent=agentVersion?"代理 v"+agentVersion:"";
    resources.hidden=true;note.hidden=false;note.textContent=text;
    charts.replaceChildren();disks.replaceChildren();quota.replaceChildren();
  }

  function stop(){
    if(!page)return;
    clearTimeout(page.timer);page.request?.abort();page.request=null;
  }
  async function read(p){
    const request=p.request=new AbortController(),start=performance.now();
    const deadline=setTimeout(()=>request.abort(),5000);
    let delay=2000;
    try{
      const res=await sessionFetch({method:"POST",cache:"no-store",signal:request.signal,
        headers:{"X-Rewire":"node-sessions","X-Rewire-View":"chat-controls-v1","X-Rewire-Session":p.id,"Content-Type":"application/json"},
        body:JSON.stringify({op:"web-host"})});
      const data=res.status===403?{reason:"restricted"}:await res.json();
      if(p.request!==request||!sheet.open)return;
      if(data.reason==="restricted"){
        message("仅查看会话","此设备没有查看主机资源的权限。");delay=0;
      }else if(data.reason==="host-offline"){
        message("离线","主机重新连接后会自动刷新。");delay=5000;
      }else if(data.reason==="host-legacy"&&data.id===p.id){
        message("暂不支持","查看主机状态需要 0.23.0 或更高版本的代理。",data.agentVersion);delay=15000;
      }else if(res.ok&&data.ok&&data.id===p.id){
        render(data.frame,data.agentVersion);
      }else throw Error();
    }catch{
      if(p.request===request&&sheet.open)message("暂不可用","主机未及时响应，正在重试。");
    }finally{
      clearTimeout(deadline);
      if(p.request===request){
        p.request=null;
        if(delay&&sheet.open&&!document.hidden)
          p.timer=setTimeout(()=>read(p),Math.max(500,delay-(performance.now()-start)));
      }
    }
  }
  function refresh(){
    if(!page||!sheet.open||document.hidden)return;
    const group=groups.find(g=>hostId(g)===page.id);
    if(group){
      const name=headerAgent(group);
      if(el("host-name").textContent!==name)el("host-name").textContent=name;
    }
    const key=JSON.stringify([canWrite,!!group,group?.createBinding,group?.ready]);
    if(page.key===key)return;
    stop();page.key=key;
    if(!canWrite)return message("仅查看会话","此设备没有查看主机资源的权限。");
    if(!group)return message("离线","主机重新连接后会自动刷新。");
    message("","正在读取主机状态…");read(page);
  }
  function show(id){
    if(!id||page?.id===id||!groups.some(g=>hostId(g)===id))return;
    projects.preview.close();direct?.leave();
    stop();
    page={id};
    if(handset)sheet.showModal();
    else{
      closePanel();
      if(singleColumn())toggle(false);
      media.leave();
      switchPage(true);
      if(!sheet.open)sheet.show();
      el("host-title").focus({preventScroll:true});
    }
    body.scrollTop=0;refresh();
  }
  function close(){
    if(!page)return;
    stop();page=null;
    sheet.close();el("host-name").textContent="";message("","");
    if(!handset){
      switchPage(false);
      title.focus({preventScroll:true});
    }
  }
  function hide(){
    if(page){stop();page.key=null;message("","正在读取主机状态…")}
  }
  function update(){
    if(!handset){if(page){selectHost();refresh()}return}
    for(const link of links){
      link.disabled=!view||view.id!==id||!hostId(target?.group);
      if(link.disabled)link.removeAttribute("aria-label");
      else link.setAttribute("aria-label","查看主机状态 · "+agentTitle(target.group));
    }
    refresh();
  }
  for(const link of links)link.addEventListener("click",()=>show(hostId(target?.group)));
  el("host-close").addEventListener("click",close);
  sheet.addEventListener("cancel",e=>{e.preventDefault();close()});
  onBackdrop(sheet,close);
  document.addEventListener("visibilitychange",()=>document.hidden?hide():refresh());
  window.addEventListener("pagehide",hide);
  window.addEventListener("pageshow",refresh);
  return {show,update,close};
}
// The unselected phone view and the switcher share one directory and all its actions.
function createPhoneHome(){
  const page=el("phone-home"),intro=el("home-intro"),status=el("home-status");
  const orbit=el("home-orbit"),canvas=orbit.querySelector("canvas"),signals=el("home-signals");
  const root=document.documentElement;
  intro.querySelector("h1").append(room.querySelector(".picker-head .wordmark"));
  let routes=[],last="";
  const resize=typeof ResizeObserver!=="undefined"?new ResizeObserver(paint):null;

  function show(retrying=false){
    if(page.hidden){
      // A slow first read may have left the switcher open over the loading view.
      if(phonePicker.open)closePicker();
      intro.querySelector("header").append(el("install"));
      mountPhoneDirectory(el("home-directory"));
      root.classList.add("at-home");
      page.hidden=false;
      resize?.observe(orbit);
    }
    if(document.title!=="Rewire")document.title="Rewire";
    // A poll can change a session''s state without changing any of the host paths.
    routes=groups.map(g=>!retrying&&g.ready&&g.sessions.some(s=>s.online!==false));
    const online=routes.filter(Boolean).length,count=groups.reduce((n,g)=>n+g.sessions.length,0);
    const text=retrying?"正在重新连接…":groups.length?online+" 台主机在线　·　"+count+" 个会话":"等待主机上线";
    status.toggleAttribute("data-online",online>0);
    if(status.textContent!==text)status.textContent=text;
    paint();
  }
  function close(){
    if(page.hidden)return;
    resize?.disconnect();
    last="";
    root.classList.remove("at-home");
    page.hidden=true;
    mountPhoneDirectory(phonePicker);
    menuAppearance.after(el("install"));
    signals.replaceChildren();
    canvas.width=canvas.height=0;
    opener.focus({preventScroll:true});
  }
  function paint(){
    if(page.hidden)return;
    const w=orbit.clientWidth,h=orbit.clientHeight,dpr=Math.min(3,devicePixelRatio);
    const key=[w,h,dpr,routes].join("/");
    if(!w||!h||last===key)return;
    last=key;
    const ctx=canvas.getContext("2d");
    if(!ctx)return;
    canvas.width=Math.round(w*dpr);
    canvas.height=Math.round(h*dpr);
    // Draw the light field once in logical units. Only the small highlights travel.
    const scale=h/260,half=w/(2*scale),tau=2*Math.PI;
    ctx.scale(dpr,dpr);
    ctx.translate(w/2,h/2);
    ctx.scale(scale,scale);
    let seed=42;
    const random=()=>((seed=seed*16807%2147483647)/2147483647);
    function glow(x,y,r,color,opacity){
      const fill=ctx.createRadialGradient(x,y,0,x,y,r);
      fill.addColorStop(0,"rgba("+color+","+opacity+")");
      fill.addColorStop(1,"rgba("+color+",0)");
      ctx.fillStyle=fill;
      ctx.fillRect(x-r,y-r,2*r,2*r);
    }
    for(let i=0;i<470;i++){
      const x=(2*random()-1)*half,y=(2*random()-1)*130;
      const size=.22+random()**5*1.05;
      ctx.fillStyle="rgba(42,98,145,"+(.08+.54*random())+")";
      ctx.fillRect(x,y,size,size);
    }

    // A thread enters from the left or right and winds toward the same empty centre.
    function point(t,side,spread){
      const sweep=t*tau*(.95+spread*.12),entry=Math.exp(-sweep*1.65);
      const radius=57+(half-27)*entry+20*Math.exp(-sweep*.43)
        +spread*(12+11*Math.cos(2*sweep+.8))*(1-t*.8);
      const angle=sweep-.34+.21*spread*Math.cos(sweep*1.3)+.15*Math.cos(sweep);
      return [side*radius*Math.cos(angle),side*radius*Math.sin(angle)];
    }
    function strand(side,spread,width,color){
      ctx.strokeStyle=color;ctx.lineWidth=width;
      ctx.beginPath();
      for(let i=0;i<=180;i++)ctx.lineTo(...point(i/180,side,spread));
      ctx.stroke();
    }
    for(const side of [-1,1]){
      const hue=side===1?"26,76,150":"8,146,179";
      glow(-side*32,side*46,82,hue,.09);
      glow(side*124,side*46,65,hue,.065);
      for(let i=0;i<55;i++){
        const s=2*i/54-1;
        strand(side,s,.33,"rgba("+hue+","+(.09+.36*(1-Math.abs(s)))+")");
      }
      ctx.fillStyle="rgb("+hue+")";
      for(let i=0;i<3400;i++){
        const spread=(random()-.5)*3.4;
        const [x,y]=point(random(),side,spread);
        const size=.18+random()**4*.95;
        ctx.globalAlpha=.07+random()*.56;
        ctx.fillRect(x+random()*7-3.5,y+random()*7-3.5,size,size);
      }
      ctx.globalAlpha=1;
    }
    // Alternate banks. Offline hosts keep their line but emit no signal.
    const fragment=document.createDocumentFragment();
    for(let i=0;i<routes.length;i++){
      const side=i%2?-1:1,spread=Math.sin(i*2.4+.7)*.84,active=routes[i];
      strand(side,spread,.8,active?"#15589899":"#6e87953d");
      if(!active)continue;
      const pulse=label("i","");
      const path=[];
      for(let k=0;k<=80;k++){
        const [x,y]=point(k/80,side,spread);
        path.push((x*scale+w/2).toFixed(1)+" "+(y*scale+h/2).toFixed(1));
      }
      pulse.style.offsetPath=''path("M''+path.join("L")+''")'';
      pulse.style.animationDelay=-(i*2.4+1)+"s";
      fragment.append(pulse);
    }
    signals.replaceChildren(fragment);
  }
  return {show,close};
}
const journal=createJournal();
const progress=createActivity();
const media=createMedia();
media.box.addEventListener("keydown",sendOnEnter);
const hostPage=createHostPage();
const mobile=handset?setupPhone():null;
const home=handset?createPhoneHome():null;
// Match the Windows owner workspace, even in a narrow desktop window.
// Only mobile owners mount private chats here. Members use web-account.js.
if(phone&&window.mountRewireChats){
  let position;
  direct=window.mountRewireChats({
    handset,
    unread(total){
      if(!handset)return;
      const count=el("chats-unread");
      count.hidden=!total;count.textContent=total?String(total):"";
      opener.classList.toggle("dm-unread",!!total);
      if(total)opener.setAttribute("aria-describedby","chats-tab");
      else opener.removeAttribute("aria-describedby");
    },
    beforeEnter(){
      projects.preview.close();
      const top=list.scrollTop;
      position={id,top,pinned:list.scrollHeight-top-list.clientHeight<95};
      media.leave();rememberDraft();
    },
    enter(){
      hostPage.close();
      toggle(false);
      home?.close();
      directoryTab(false);
      drawPicker();
    },
    leave(back){
      document.title="Rewire · "+title.textContent;
      drawPicker();layout();size();
      if(position?.id===id)list.scrollTop=position.pinned?list.scrollHeight:position.top;
      position=null;
      if(handset){
        directoryTab(!!back);
        if(!id)home.show();
        else if(back)toggle(true);
      }
    }
  });
  if(handset){
    mountPhoneDirectory(phonePicker);
    el("directory-tabs").hidden=false;
    el("sessions-tab").addEventListener("click",()=>directoryTab(false));
    el("chats-tab").addEventListener("click",()=>directoryTab(true));
    phonePicker.addEventListener("close",()=>{if(!phonePicker.open)directoryTab(false)});
    directoryTab(false);
  }
}
setChoice(readChoice());
autoChoose=!id;
heading("对话","正在连接…");
welcome("正在查找会话","");
toggle(false);controls();resume();
})();'
]

{ #category : 'node sessions' }
RwHomePage class >> chatStyles [
    ^ '/* One full-height room. The history and directory scroll independently. */
body{padding:env(safe-area-inset-top) env(safe-area-inset-right) 0 env(safe-area-inset-left);display:flex;flex-direction:column;height:100vh;height:100dvh;min-height:min(240px,100dvh)}
.room{position:relative;min-height:0;flex:1;display:flex;flex-direction:column}
.room-grid{position:relative;display:grid;grid-template-columns:var(--rail-width,var(--rw-chat-sidebar)) minmax(0,1fr);flex:1;min-height:0;grid-template-rows:minmax(0,1fr)}
.picker,.conversation{display:flex;min-width:0;min-height:0;flex-direction:column}
.picker{background:var(--rail)}
.picker-head,.node-label,.room-head,.room-heading,.send-row,.context-after{display:flex;align-items:center}
.picker-head{min-height:var(--rw-chat-header);padding:0 var(--lg);gap:var(--sm)}
.picker-head h2{font-size:var(--ui);font-weight:var(--rw-weight-group)}
#agent-count,.session-item small,.node-label small,.directory-note,#room-sub,#send-note,.context-after,#welcome-note{font-size:var(--note);line-height:var(--rw-leading-note);color:var(--quiet)}
#agent-count{margin-left:auto}
#picker-close{display:none}
#session-list,.history{overscroll-behavior:contain;overflow:auto;scrollbar-width:thin;scrollbar-color:var(--edge) transparent;overflow-wrap:anywhere}
#session-list{padding:0 var(--rw-chat-nav-inset) var(--lg);flex:1}
.directory-note{padding:var(--sm)}
/* The overview is mounted only for desktop account readers. Its width follows
   the adjustable sidebar, independently of the viewport''s phone breakpoint. */
.overview-bar{container:overview / inline-size;display:flex;flex:none;gap:0;height:var(--rw-chat-nav-height);margin:0 var(--rw-chat-nav-inset) var(--sm);border-radius:var(--row);color:var(--quiet);font-size:var(--note);white-space:nowrap}
.overview-count{display:inline-flex;align-items:center;justify-content:center;flex:1;min-width:0;gap:2px}
.overview-count[data-overview=unread]{flex:.82}
.overview-count svg{width:13px;height:13px}
.overview-bar .overview-dot{margin-inline:2px}
.overview-count.has-items{color:var(--ink)}
.overview-bar:is(:hover,:focus-visible),.overview-panel button:is(:hover,:focus-visible){background:var(--over);color:var(--ink)}
.overview-bar[aria-expanded=true]{background:var(--selected);color:var(--ink)}
.overview-bar b,.overview-panel h3 span:last-child{font-variant-numeric:tabular-nums;font-weight:var(--rw-weight-group)}
@container overview (width < 182px){.overview-label{display:none}}
@container overview (width < 214px){.overview-bar.wide-count .overview-label{display:none}}
.overview-panel h3 svg,.overview-marks svg{width:14px;height:14px;flex:none}
.overview-dot{display:inline-block;flex:none;width:7px;height:7px;margin-inline:3px;border-radius:50%;background:currentColor}
.overview-marks{display:inline-flex;align-items:center;margin-left:auto;gap:2px;color:var(--ink)}
.overview-marks .overview-dot{margin-inline:2px}
button[aria-expanded=true]>.overview-marks{display:none}
.overview-marks .overview-warning,.has-items .overview-warning,.overview-line .overview-checked{color:var(--rw-color-error)}
.overview-marks .spinner{color:var(--muted);order:1}
.overview-panel{position:fixed;z-index:18;display:flex;flex-direction:column;width:min(370px,calc(100vw - 16px));border:var(--rule);border-radius:var(--field);background:var(--paper);color:var(--ink);box-shadow:var(--elevation);font-size:var(--ui);overflow:hidden}
.overview-title,.overview-panel h3,.overview-line{display:flex;align-items:center;gap:var(--sm)}
.overview-title{padding:var(--sm) var(--sm) var(--sm) var(--lg);justify-content:space-between;border-bottom:var(--rule)}
.overview-title h2,.overview-panel h3{margin:0;font-size:var(--ui);font-weight:var(--rw-weight-group)}
.overview-title button,.overview-checked{height:var(--rw-control-small);border-radius:var(--row)}
.overview-title button{width:var(--rw-control-small);color:var(--muted)}
.overview-note{margin:0;padding:var(--sm) var(--lg);font-size:var(--note);color:var(--rw-color-error)}
.overview-list{overflow:auto;overscroll-behavior:contain;scrollbar-width:thin;padding:var(--sm)}
.overview-list section{outline:none}
.overview-list section+section{margin-top:var(--sm);padding-top:var(--xs);border-top:var(--rule)}
.overview-panel h3{padding:var(--sm);color:var(--muted);font-size:var(--note)}
.overview-panel h3 span:last-child{margin-left:auto}
.overview-empty{margin:0;padding:var(--sm) var(--sm) var(--sm) calc(14px + 2 * var(--sm));font-size:var(--note);color:var(--quiet)}
.overview-entry{display:grid;flex:1;min-width:0;grid-template-columns:auto minmax(0,1fr) auto;gap:2px var(--sm);border-radius:var(--row);padding:var(--sm);text-align:left;line-height:var(--rw-leading-ui)}
.overview-entry .session-symbol{width:16px;height:16px}
.overview-name,.overview-path{white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.overview-entry .overview-name{font-weight:var(--rw-weight-group)}
.overview-status,.overview-path,.overview-checked{font-size:var(--note);color:var(--muted);line-height:var(--rw-leading-note)}
.overview-path{grid-column:2/-1;color:var(--quiet)}
.overview-checked{padding-inline:var(--sm)}
.agent-block+.agent-block{margin-top:var(--rw-chat-group-gap)}
.session-item,.node-label{font-size:var(--ui);line-height:var(--rw-leading-ui);min-height:var(--rw-chat-nav-height);gap:var(--sm);padding-inline:var(--sm);text-align:left}
.node-label{color:var(--ink);font-weight:var(--rw-weight-group)}
.node-label svg{color:var(--muted)}
.host-more{flex:none}
.node-label small,.session-item small{font-weight:var(--rw-weight-note);flex:none;font-variant-numeric:tabular-nums}
.node-name,.pick-name,#room-sub,#room-title{white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.session-item{width:100%;justify-content:flex-start;color:var(--muted);border-radius:var(--row);padding-left:var(--rw-chat-nav-indent)}
.session-item small{margin-left:auto}
/* Keep selection, keyboard focus and press feedback independent of mouse hover. */
@media(hover:hover) and (pointer:fine){
  .session-item:enabled:hover,.node-label:hover{background:var(--over)}
  html:not(.handset) .node-label button:enabled:hover{background:transparent}
  #picker-open:hover,.picker-foot :is(a,button):hover{background:var(--over);color:var(--ink)}
  #rail-width:hover::after{background:var(--edge)}
  #send:enabled:hover{background:var(--rw-color-action-hover)}
  .room-head :is(#model,#usage):hover{background:var(--over)}
  #toggle-pause.resume:enabled:hover,#save-options:enabled:hover{background:var(--rw-base-graphite)}
  .grip:enabled:hover{background:transparent}
  .grip:enabled:hover::before{background:var(--rw-color-soft-icon)}
  #appearance-icons button:hover,#appearance-groups button[aria-pressed=false]:hover,#appearance-upload:hover{background:var(--over)}
  .media-tool:enabled:hover,.drop-part:hover,.sent-part[role=button]:hover{background:var(--over)}
  html:not(.handset) .phone-cancel:enabled:hover{background:var(--over)}
}
.session-item[aria-current=true]:enabled{background:var(--rw-chat-nav-fill);color:var(--ink);font-weight:var(--rw-weight-selected)}
/* One header in the conversation pane, even when the rail is resized. */
.conversation{position:relative;container:status / inline-size}
.room-head,.file-head{flex:none;gap:var(--sm);height:var(--rw-chat-header);margin:0 var(--rw-chat-gutter);border-bottom:var(--rule)}
.room-head{position:relative;z-index:3;color:var(--muted)}
#picker-open{color:var(--rw-color-soft-icon);border-radius:var(--row)}
#picker-open:focus-visible{background:var(--over);color:var(--ink)}
#picker-open svg:not(.art){width:var(--rw-chat-caption-icon);height:var(--rw-chat-caption-icon)}
.room-heading{min-width:0;gap:var(--xs);flex:1}
#room-status,#header-waiting{font-size:var(--note);color:var(--quiet);flex:none;white-space:nowrap}
#room-status:empty,#header-waiting:empty{display:none}
@media(min-width:740px){.room:not(.collapsed) #header-waiting{display:none}}
#room-sub{flex:0 20 var(--host-width,auto);min-width:min(var(--host-min,72px),var(--host-width,44px));max-width:200px;font-size:var(--ui);text-overflow:clip}
#room-title{font-size:var(--rw-type-title);line-height:var(--rw-leading-title);min-width:0;flex:0 1 auto}
#room-title.selected::before{content:"/";margin-right:var(--xs);color:var(--rw-color-soft-icon);font-size:var(--ui)}
/* The same toggle stays above the host view and follows the resizable sidebar. */
#caption{display:flex;align-items:center;flex:none;position:relative;z-index:5;color:var(--rw-base-graphite);font-size:var(--ui);user-select:none}
.choosing #caption{display:none}
html:not(.handset) #caption{position:absolute;top:0;left:var(--sm);height:var(--rw-chat-header)}
html:not(.handset) .room:has(#picker-open[aria-expanded=false]) .conversation :is(.room-head,.sheet-head,.file-head){
  margin-left:calc(var(--rw-control-small) + 2 * var(--sm))
}
.flyout{position:absolute;left:0;top:calc(100% + var(--xs));width:var(--rw-menu-panel);max-width:calc(100vw - var(--xxl));max-height:calc(100dvh - 56px - env(safe-area-inset-top));overflow:auto;overscroll-behavior:contain;padding:var(--rw-menu-inset);background:var(--paper);color:var(--ink);border:var(--rule);border-radius:var(--panel);box-shadow:var(--elevation)}
#session-list{padding-top:var(--sm)}
#rail-width{position:absolute;z-index:2;inset-block:0;left:calc(var(--rail-width,var(--rw-chat-sidebar)) - 4px);width:8px;cursor:col-resize;touch-action:none}
#rail-width::after{content:"";position:absolute;inset:0 auto 0 4px;width:1px}
#rail-width:focus-visible::after,.resizing #rail-width::after{background:var(--edge)}
.resizing{cursor:col-resize;user-select:none}
.spinner:not(.art){width:14px;height:14px;flex:none;animation:spin .85s linear infinite}
.session-item .spinner,.group-toggle .spinner{margin-left:auto}
@keyframes spin{to{transform:rotate(360deg)}}
@media(prefers-reduced-motion:reduce){.spinner:not(.art){animation:none}}
@media(min-width:740px){
  html:not(.handset) .room:not(.collapsed) #caption{
    left:calc(var(--rail-width,var(--rw-chat-sidebar)) - var(--md) - var(--rw-control-small))
  }
  .room.collapsed .room-grid{grid-template-columns:minmax(0,1fr)}
  .room.collapsed :is(.picker,#rail-width){display:none}
}
.conversation{--inset:max(var(--rw-chat-gutter),calc((100% - var(--rw-chat-column))/2))}
.history{position:relative;padding:var(--sm) var(--inset) var(--lg);min-height:0;flex:1}
.history:focus-visible{outline-offset:-3px}
.history:empty{display:none}
.bubble{white-space:pre-wrap;overflow-wrap:anywhere;font:var(--rw-chat-reply-weight) var(--rw-chat-reply-size)/var(--rw-chat-reply-leading) var(--rw-font-ui)}
.reply-md{color:var(--text);white-space:normal;min-width:0;max-width:100%;overflow-wrap:anywhere}
.reply-md :is(p,h1,h2,h3,h4,h5,h6,ul,ol,blockquote,pre,hr,.table-wrap){margin:0 0 var(--md)}
.reply-md :is(h1,h2,h3,h4,h5,h6){margin-block:var(--lg) var(--sm);font-weight:var(--rw-font-strong);line-height:calc(1em + var(--sm));color:var(--ink)}
.reply-md h1{font-size:calc(var(--rw-type-body) + 6px)}
.reply-md h2{font-size:calc(var(--rw-type-body) + 4px)}
.reply-md h3{font-size:var(--rw-type-title)}
.reply-md h4{font-size:calc(1em + 1px)}
.reply-md h5,.reply-md h6{font-size:1em}
.reply-md strong,.reply-md th{font-weight:var(--rw-font-strong)}
.reply-md :is(ul,ol){padding-inline-start:var(--xxl)}
.reply-md li+li,.reply-md li>:is(ul,ol){margin-top:var(--xs)}
.reply-md li.task{list-style:none;position:relative}
.reply-md li.task>input{position:absolute;inset-inline-start:calc(2px - var(--xxl));top:var(--xs);margin:0;width:var(--rw-type-body);height:var(--rw-type-body);accent-color:var(--ink)}
.reply-md blockquote{padding-inline-start:var(--md);border-inline-start:3px solid var(--rw-color-outline);color:var(--muted)}
.reply-md hr{border:0;border-top:1px solid var(--rw-color-line)}
.reply-md a{color:var(--ink);text-decoration:underline;text-decoration-color:var(--quiet);text-underline-offset:3px}
.reply-md code{background:var(--rw-color-subtle);border-radius:var(--xs);padding:1px var(--xs);font:0.94em/1.5 var(--rw-font-mono);white-space:pre-wrap}
.reply-md pre{background:var(--rw-color-subtle);border:1px solid var(--rw-color-line);border-radius:var(--rw-radius-field);padding:var(--sm) var(--md);max-width:100%;overflow:auto;white-space:pre-wrap}
.reply-md pre code{display:block;padding:0;tab-size:4;overflow-wrap:anywhere}
.reply-md .table-wrap{max-width:100%;overflow-x:auto}
.reply-md table{border-collapse:collapse;max-width:100%}
.reply-md th,.reply-md td{border:1px solid var(--rw-color-line);padding:var(--xs) var(--sm);min-width:5em;text-align:start}
.reply-md th{background:var(--rw-color-subtle)}
.reply-md table .right{text-align:right}
.reply-md table .center{text-align:center}
.reply-md :first-child{margin-top:0}
.reply-md :last-child{margin-bottom:0}
.bubble.mine>p{margin-left:auto;width:fit-content;max-width:min(var(--rw-chat-question-max),88%);padding:var(--rw-chat-bubble-pad-y) var(--rw-chat-bubble-pad-x);border-radius:var(--rw-chat-user-radius);background:var(--rw-chat-user-fill);color:var(--ink)}
.bubble.mine .sent-part{display:inline-flex;align-items:center;vertical-align:middle;max-width:calc(100% - .3em);gap:.28em;margin:0 .12em;padding:0 .4em;line-height:1.36;border-radius:.42em;background:var(--selected);color:var(--ink);white-space:nowrap}
.sent-part .sent-icon{width:1em;height:1em;flex:none}
/* Wrap the whole voice control. A fit-content bubble can otherwise clip
   the last second by a fraction of a pixel and trigger an ellipsis. */
.sent-part[data-kind=voice]{min-width:max-content}
.sent-part[data-kind=file] bdi{min-width:0;overflow:hidden;text-overflow:ellipsis}
.bubble+.mine,.context-after+.mine{margin-top:var(--rw-chat-turn-gap)}
.mine+.bubble{margin-top:var(--rw-chat-pair-gap)}
.bubble>time{display:block;margin-top:var(--xs);color:var(--quiet);font:var(--rw-weight-note) var(--note)/var(--rw-leading-note) var(--rw-font-ui);font-variant-numeric:tabular-nums;white-space:nowrap}
.bubble.mine>time{text-align:right}
.bubble .byline{display:block;position:absolute;clip-path:inset(50%);width:1px;height:1px;overflow:hidden}
.failed{color:var(--muted);font-size:var(--ui)}
.warning-icon:not(.art){width:var(--lg);height:var(--lg);vertical-align:-.18em;margin-right:var(--xs);color:var(--rw-color-error)}
.context-after{gap:var(--md);margin-top:var(--rw-chat-turn-gap)}
.context-after::before,.context-after::after{content:"";height:var(--rw-control-stroke);background:var(--line);flex:1}
#welcome{display:flex;align-items:center;justify-content:center;flex-direction:column;text-align:center;gap:var(--sm);padding:var(--lg);flex:1;min-height:0;overflow:auto;overflow-wrap:anywhere}
#welcome .room-icon{margin-bottom:var(--xs)}
#welcome-note{font-size:var(--ui);line-height:var(--rw-leading-ui);max-width:32em}
#connect-help{margin-top:var(--sm);min-height:var(--rw-control-normal);padding-inline:var(--md);border:var(--rule)}
.compose{width:min(var(--rw-chat-column),calc(100% - 2 * var(--rw-chat-gutter)));margin-inline:auto}
.compose{padding-block:var(--xs) max(var(--md),env(safe-area-inset-bottom));flex:none}
#room-warning{color:var(--rw-color-error);font-size:var(--ui);line-height:var(--rw-leading-ui);padding:var(--sm) var(--xs);overflow-wrap:anywhere}
.writebox{position:relative;display:flex;flex-direction:column;min-height:var(--rw-chat-composer-min);max-height:var(--rw-chat-composer-max);gap:var(--rw-chat-composer-gap);justify-content:space-between;padding:18px var(--rw-chat-composer-pad-x) var(--rw-chat-composer-pad-y);border:var(--rw-control-stroke) solid var(--rw-chat-input-border);border-radius:var(--rw-chat-input-radius);background:var(--paper);box-shadow:0 1px 4px color-mix(in srgb,var(--rw-base-ink) 5%,transparent)}
.writebox:focus-within{border-color:var(--rw-color-focus)}
#question{resize:none;width:100%;min-height:var(--rw-leading-body);max-height:calc(var(--rw-chat-composer-max) - 68px);outline:0;padding:0 var(--sm);font:var(--rw-weight-body) var(--rw-type-body)/var(--rw-leading-body) var(--rw-font-ui);color:var(--ink);border-radius:var(--field)}
#question::placeholder{color:var(--quiet);opacity:1}
#question:disabled{color:var(--quiet);-webkit-text-fill-color:var(--quiet);opacity:1}
.send-row{gap:var(--sm);min-height:var(--rw-control-small)}
#new-context{height:var(--rw-control-small);gap:var(--xs);padding:0 var(--sm);flex:none}
#new-context:enabled{color:var(--muted)}
#send-note{margin-left:auto;min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;text-align:right}
#send{width:var(--rw-control-small);height:var(--rw-control-small);flex:none;border-radius:50%;background:var(--rw-color-action);color:var(--rw-color-inverse)}
#send:disabled:not([aria-busy="true"]){background:var(--soft);color:var(--rw-color-soft-icon)}
#send svg:not(.art){width:var(--rw-chat-tool-icon);height:var(--rw-chat-tool-icon)}
#context-dialog{width:min(356px,calc(100vw - var(--xxl)));padding:var(--lg)}
#context-dialog p{font-size:var(--ui);line-height:var(--rw-leading-ui);color:var(--muted);overflow-wrap:anywhere;margin:var(--md) 0}
#context-dialog #context-target{color:var(--ink);font-weight:var(--rw-weight-selected)}
#context-dialog>div{display:flex;justify-content:flex-end;gap:var(--sm)}
#context-dialog button{height:var(--rw-control-normal);padding-inline:var(--md)}
#context-cancel{border:var(--rw-control-stroke) solid var(--edge)}
@media(max-width:739px){
  .room-grid{grid-template-columns:minmax(0,1fr)}
  #rail-width,.room:not(.choosing) .picker,.room.choosing .conversation{display:none}
  #picker-close{display:inline-flex}
  #picker-close{margin-left:auto}
  .session-item{min-height:var(--rw-space-section)}
  .conversation{--inset:var(--lg)}
  .compose{width:calc(100% - 2 * var(--lg))}
  #question{font-size:var(--rw-type-title);line-height:var(--rw-leading-ui)}
  #send,#new-context,#picker-open,#picker-close{height:var(--rw-control-normal)}
  #send,#picker-close{width:var(--rw-control-normal)}
  .bubble.mine>p{max-width:94%}
}
@media(max-height:540px){
  .compose{padding-bottom:max(var(--xs),env(safe-area-inset-bottom))}
  #welcome .room-icon{display:none}
  .history{padding-block:var(--xs)}
}

.picker-head h2,.picker-foot,.picker-foot :is(a,button){display:flex;align-items:center;gap:var(--sm)}
.picker-foot{position:relative;flex:none;gap:var(--xs);padding:var(--sm) var(--rw-chat-nav-inset) max(var(--sm),env(safe-area-inset-bottom))}
.picker-foot :is(a,button){height:var(--rw-control-normal);border-radius:var(--row);font-size:var(--ui);color:var(--muted)}
.picker-foot :is(a,button):is(:focus-visible,[aria-expanded=true]){background:var(--over);color:var(--ink)}
#archive-open{justify-content:flex-start;flex:1;min-width:0;padding-inline:var(--sm)}
#archive-open span{overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
#archive-open span:empty{display:none}
#app-more{width:var(--rw-control-normal);margin-left:auto;flex:none}
/* Anchor the menu above its trigger and keep it on screen at the narrowest rail width. */
#app-menu{--width:min(204px,calc(100vw - 2 * var(--rw-chat-nav-inset)));position:absolute;z-index:12;bottom:calc(100% - var(--xs));left:max(var(--rw-chat-nav-inset),calc(100% - var(--width) - var(--rw-chat-nav-inset)));width:var(--width);padding:var(--xs);border:var(--rule);border-radius:var(--field);box-shadow:var(--elevation);background:var(--paper)}
#app-menu :is(a,button){width:100%;justify-content:flex-start;padding-inline:var(--sm);color:var(--ink)}
[data-web-name]{margin-left:auto;max-width:48%;overflow:hidden;text-overflow:ellipsis;font-size:var(--note);color:var(--quiet)}
#app-menu a span{margin-left:auto;font-size:var(--note);color:var(--quiet)}
/* Session actions share the rail, leaving the selected conversation in place. */
.session-row{position:relative;display:flex;align-items:center}
.session-row .session-item{min-width:0}
#session-list .pin-mark{width:13px;height:13px;flex:none;margin-left:calc(-1 * var(--xs));color:var(--muted);transform:rotate(32deg)}
#session-list .session-item:has(.pin-mark){scroll-margin-top:var(--touch,var(--rw-chat-nav-height))}
.session-more,.group-more,.host-more{width:var(--rw-control-small);height:var(--rw-control-small);border-radius:var(--row);color:var(--muted)}
.session-more,.group-more{position:absolute;right:var(--xs)}
.session-more::before,.host-more::before,.group-more::before,#app-more::before{content:"";width:3px;height:3px;border-radius:50%;background:currentColor;box-shadow:-5px 0 currentColor,5px 0 currentColor}
:is(.session-more,.group-more,.host-more):is(:focus-visible,[aria-expanded=true]){color:var(--ink);background:var(--over)}
@media(hover:hover) and (pointer:fine){
  /* Keep buttons in the tab order. Mouse focus alone must not leave dots behind. */
  .session-more,.host-more,.group-more{opacity:var(--more-opacity,0);pointer-events:var(--more-events,none)}
  :is(.session-row,.node-label,.group-head):is(:hover,:has(> :focus-visible)),
  :is(.session-row,.node-label,.group-head):has(> :is(.session-more,.host-more,.group-more)[aria-expanded=true]),
  .room:not(.viewing-host,.viewing-file) .session-row.selected{
    --more-opacity:1;--more-events:auto
  }
  .session-more:hover,#archive-back:hover,:is(#archive-menu,#group-menu) button:enabled:hover{color:var(--ink);background:var(--over)}
  #archive-undo:enabled:hover{background:none;color:inherit;text-decoration-thickness:2px}
  #archive-restore:enabled:hover{background:var(--over)}
}
/* Keep the activity column fixed when a menu appears, even on rows without actions. */
html:not(.handset) #session-list .session-item{padding-right:calc(var(--rw-control-small) + var(--sm))}
html:not(.handset) #session-list .overview-marks{flex:none}
html:not(.handset) .host-fold:not(:has(+ .host-more)):has(.overview-marks),
html:not(.handset) .group-toggle:has(.overview-marks){padding-right:calc(var(--rw-control-small) + var(--sm))}
#archive-open span,#archive-back span{font-size:var(--note);color:var(--quiet);font-variant-numeric:tabular-nums}
#archive-back span{margin-left:auto}
#archive-back{margin:var(--xs) var(--rw-chat-nav-inset);padding-inline:var(--sm);height:var(--rw-control-normal);border-radius:var(--row);color:var(--ink);font-weight:var(--rw-weight-group)}
:is(#archive-menu,#group-menu){position:fixed;z-index:12;box-shadow:var(--elevation);border:var(--rule);border-radius:var(--field);background:var(--paper);padding:var(--xs);max-height:calc(100dvh - 12px);overflow:auto}
:is(#archive-menu,#group-menu) button{justify-content:flex-start;min-width:132px;width:100%;min-height:var(--touch,var(--rw-control-normal));border-radius:var(--row);padding:var(--sm) var(--md)}
#pin-action svg{transform:rotate(32deg)}
#archive-hint{padding:0 var(--md) var(--sm);font-size:var(--note);color:var(--quiet)}
#archive-notice{display:flex;align-items:center;justify-content:space-between;gap:var(--xs);margin:0 var(--rw-chat-nav-inset);padding:var(--sm) var(--md);border-radius:var(--field);background:var(--ink);color:var(--paper);font-size:var(--ui)}
#archive-undo{color:inherit;flex:none;font-weight:var(--rw-weight-group);text-decoration:underline;text-underline-offset:3px}
#archive-bar{display:flex;align-items:center;gap:var(--sm);padding:var(--md) var(--lg);border:var(--rule);border-radius:var(--panel);font-size:var(--ui);color:var(--muted)}
#archive-restore{margin-left:auto;flex:none;padding:var(--xs) var(--md);min-height:var(--rw-control-normal);color:var(--ink);border:var(--rule);border-radius:var(--row)}
.room.archived :is(.writebox,#phone-config,#session-control){display:none}
@media(max-width:739px){
  #picker-open,#picker-close{height:var(--rw-control-large)}
  #picker-close{width:var(--rw-control-large)}
}
@media(max-height:490px){
  #welcome{justify-content:safe center;padding-block:var(--xs)}
}

/* Anchor popups to the whole header so they stay inside the pane. */
#session-control{flex:none;min-width:0;max-width:calc(100% - 216px)}
.room-head :is(#presence,.meter-label){display:none}
.room-head :is(#model,#usage){background:var(--rail);border-radius:var(--row)}
.room-head :is(#model,#usage)[aria-expanded=true]{background:var(--over)}
.room-head #toggle-pause:not(.upgrade){width:var(--rw-control-small);padding:0}
.room-head #toggle-pause svg:not(.spinner){width:18px;height:18px}
.room-head #toggle-pause.upgrade{padding-inline:var(--xs);font-size:var(--note)}
.session-strip,.session-strip button,#presence{display:flex;align-items:center;gap:var(--sm);font-size:var(--ui);line-height:var(--rw-leading-ui);color:var(--rw-base-graphite);white-space:nowrap}
.session-strip{min-width:0}
#presence{margin-right:auto;gap:6px;flex:none;font-weight:var(--rw-weight-control);overflow:hidden;font-variant-numeric:tabular-nums}
#presence:before{content:"";width:7px;height:7px;border-radius:50%;background:var(--rw-color-soft-icon);flex:none}
#presence[data-state=idle]:before{background:#24866a}
#presence[data-state=active]:before{background:#397ad8}
#presence[data-state=paused]:before{background:#b37a26}
.session-strip button{flex:none;height:var(--rw-control-small);padding:0 var(--sm);border-radius:var(--field);font-weight:var(--rw-weight-ui)}
.session-strip button[aria-expanded=true]{background:var(--over)}
.session-strip .arrow:not(.art){width:14px;height:14px;color:var(--quiet)}
.session-strip button[aria-expanded=true] .arrow{transform:rotate(180deg)}
#model,#usage{gap:var(--xs)}
#model{min-width:0;flex:0 1 auto;overflow:hidden}
#model :is(#model-title,#effort){max-width:152px;overflow:hidden;text-overflow:ellipsis;min-width:0}
#model #model-title{font-weight:var(--rw-weight-selected)}
#model #effort{max-width:84px;flex:none;color:var(--quiet)}
#model i{height:12px;width:1px;flex:none;background:var(--rw-color-outline);margin-inline:var(--xs)}
#fast{color:var(--muted)}
#model.accelerated #fast{font-weight:var(--rw-weight-selected);color:var(--ink)}
#usage .meter:not(.art){width:16px;height:16px;stroke-width:2;stroke-linecap:butt}
#usage .meter circle:first-child{stroke:var(--edge)}
#usage.nearly-full{color:#a65b16}
#toggle-pause{border:var(--rule);padding-inline:var(--md);font-weight:var(--rw-weight-control);color:var(--ink)}
#toggle-pause:disabled{color:var(--quiet)}
#toggle-pause.resume:enabled{background:var(--ink);color:var(--paper);border-color:var(--ink)}
.flyout{top:100%;width:min(100%,var(--rw-chat-panel-width));font-size:var(--ui);line-height:var(--rw-leading-ui);padding:var(--sm);scrollbar-width:thin;outline:none}
.flyout button,.flyout p{width:100%;min-height:var(--rw-control-normal);display:flex;align-items:center;justify-content:flex-start;padding:var(--xs) var(--sm);gap:var(--sm);text-align:left;font-weight:var(--rw-weight-ui);border-radius:var(--field);font-size:var(--ui)}
.flyout p{color:var(--muted)}
.flyout :is(button,p) span{margin-left:auto;max-width:66%;overflow:hidden;white-space:nowrap;text-overflow:ellipsis;color:var(--rw-base-graphite);font-variant-numeric:tabular-nums}
.flyout button .next{width:13px;height:13px;color:var(--quiet)}
.flyout #usage-hint,.flyout .option-note{font-size:var(--note);line-height:var(--rw-leading-note);color:var(--quiet)}
.flyout #new-context,.panel-actions{margin-top:var(--xs);border-top:var(--rule);padding-top:var(--sm)}
.flyout #new-context{height:auto;border-radius:0;justify-content:center}
.flyout #new-context:enabled{color:var(--ink)}
.panel-actions{display:flex;gap:var(--xs);justify-content:flex-end}
.panel-actions button{width:auto;padding-inline:var(--md);justify-content:center;font-weight:var(--rw-weight-control)}
#reset-options{margin-right:auto;color:var(--muted);padding-inline:var(--xs);font-size:var(--note)}
#cancel-options{border:var(--rule)}
#save-options:enabled{background:var(--ink);color:var(--paper)}
#switch-fast .switch{position:relative;width:26px;height:16px;border-radius:9px;background:var(--edge)}
.switch::after{content:"";position:absolute;left:2px;top:2px;width:12px;height:12px;border-radius:50%;background:var(--paper)}
#switch-fast[aria-checked=true] .switch{background:var(--ink)}
[aria-checked=true] .switch::after{left:12px}
#back-options{font-weight:var(--rw-weight-group)}
#back-options svg{width:15px;height:15px}
#model-search{width:100%;margin:var(--xs) 0;padding:var(--sm);border:var(--rule);border-radius:var(--field);font:inherit;color:var(--ink);background:var(--paper)}
#phone-sheet #model-search{font-size:16px}
.option-list{max-height:min(42dvh,300px);overflow:auto;scrollbar-width:thin}
.option-list button{overflow-wrap:anywhere}
.option-list [aria-pressed=true] svg{margin-left:auto}
/* The queue expands above the text field, keeping the draft in place. */
.grip{height:18px;display:flex;align-items:center;justify-content:center;border-radius:var(--row);width:100%;cursor:pointer;touch-action:none}
.grip::before{content:"";width:38px;height:4px;border-radius:4px;background:var(--rw-color-outline)}
.grip:focus-visible::before{background:var(--rw-color-soft-icon)}
#show-calls{position:absolute;top:0;left:0}
#show-calls:disabled,#show-calls[aria-expanded=true]::before{visibility:hidden}
#call-queue{overflow:hidden;background:var(--paper);border:var(--rule);border-radius:var(--rw-chat-input-radius);margin-bottom:var(--sm)}
#call-queue h3,.call-entry,.call-empty{font-size:var(--ui);line-height:var(--rw-leading-ui);font-weight:var(--rw-weight-ui);color:var(--muted)}
#call-queue h3{padding:var(--xs) var(--lg) var(--sm);border-bottom:var(--rule);color:var(--ink);font-weight:var(--rw-weight-selected)}
#call-count{margin-left:var(--sm);font-variant-numeric:tabular-nums;color:var(--quiet)}
#queue-rows{max-height:min(30dvh,320px);padding:var(--xs) var(--lg);overflow:auto;overscroll-behavior:contain;scrollbar-width:thin;outline-offset:-3px}
.call-entry,.call-empty{padding-block:var(--sm);overflow-wrap:anywhere}
.call-entry strong{font-weight:var(--rw-weight-group);color:var(--ink)}
.call-entry p{font-size:var(--note);line-height:var(--rw-leading-note);margin-top:var(--xs)}
.call-id{color:var(--quiet);white-space:pre-wrap}
.media-tool{width:var(--rw-control-small);height:var(--rw-control-small);color:var(--quiet);cursor:default;flex:none}
.media-tool svg:not(.art){width:var(--rw-chat-tool-icon);height:var(--rw-chat-tool-icon)}
#welcome .room-icon{background:transparent;width:40px;height:40px;margin-bottom:var(--xs)}
#welcome .room-icon .brand-icon{width:40px;height:40px}
#welcome-note:empty{display:none}
@media(max-width:739px){
  .media-tool{height:var(--rw-control-normal)}
  .flyout button{min-height:var(--rw-control-large)}
  #question{max-height:calc(var(--rw-chat-composer-max) - 72px)}
}
@container status (width < 608px){
  .room-head,.file-head{--host-min:44px;gap:var(--xs);margin-inline:var(--md)}
  #session-control{max-width:calc(100% - 184px)}
  .room-head .session-strip{gap:var(--xs)}
  .room-head :is(#model,#usage){padding-inline:var(--xs);gap:3px}
  .room-head #model #model-title[data-short]{font-size:0}
  .room-head #model-title[data-short]::before{content:attr(data-short);font-size:var(--ui)}
  .room-head #model #effort{max-width:46px}
  .room-head #model i{margin-inline:1px}
}
@container status (width < 500px){
  .room-head #model :is(i,#fast),.room-head .arrow{display:none}
  .room-head :is(#model,#usage){font-size:var(--note)}
  .room-head #model-title[data-short]::before{font-size:var(--note)}
  #session-control{max-width:calc(100% - 166px)}
  #room-title{font-size:var(--rw-type-body)}
}
@container status (width < 405px){
  .room-head #model #effort,.room-head #usage .meter{display:none}
  #session-control{max-width:calc(100% - 150px)}
  .room-head,.file-head{margin-inline:var(--sm);--host-min:32px}
  .room-head #header-waiting{max-width:44px;overflow:hidden;text-overflow:ellipsis}
}
@container status (width < 354px){
  .room-head #room-sub,.room-head #room-title::before{display:none}
  #session-control{max-width:calc(100% - 136px)}
}
@media(max-height:540px){
  #queue-rows{max-height:24dvh}
  #call-queue{position:absolute;bottom:100%;left:0;right:0;box-shadow:var(--elevation);z-index:1}
  .compose{position:relative}
  #question{max-height:clamp(22px,calc(30dvh - 72px),78px)}
  .writebox{max-height:clamp(94px,30dvh,var(--rw-chat-composer-max))}
}

.session-symbol{width:var(--rw-type-title);height:var(--rw-type-title);flex:none;vertical-align:middle}
#room-title .session-symbol{margin-right:var(--xs);vertical-align:-.16em}
#edit-session{flex:none;width:var(--rw-control-small);height:var(--rw-control-small);color:var(--muted);border-radius:var(--row)}
canvas.session-symbol{border-radius:20%}
/* Match the agent''s centered 384px card even in a narrow desktop window. */
#appearance-dialog[open]{
  display:flex;flex-direction:column;position:fixed;inset:0;margin:auto;overflow:hidden;
  width:384px;max-width:calc(100% - var(--xxl));max-height:calc(100dvh - var(--xxl));padding:var(--xl)
}
html:not(.handset) #appearance-dialog{--touch:var(--rw-control-small)}
html:not(.handset) #appearance-dialog .sheet-head{display:flex;justify-content:space-between;min-height:var(--touch);border:0}
html:not(.handset) #appearance-close{border-radius:var(--row)}
html:not(.handset) #appearance-close svg{width:var(--rw-control-icon);height:var(--rw-control-icon)}
html:not(.handset) #appearance-body{margin-inline:calc(-1 * var(--xs));padding-top:var(--xs)}
html:not(.handset) .appearance-actions{border:0;padding-top:0}
#appearance-form{font-size:var(--ui);line-height:var(--rw-leading-ui);color:var(--ink);display:flex;flex-direction:column;min-height:0}
#appearance-body{display:grid;grid-template-columns:minmax(0,1fr);gap:var(--md);align-content:start;padding:var(--md) var(--xs);scroll-padding-block:var(--sm)}
.appearance-heading,.appearance-device,.appearance-identity,.appearance-files{display:flex;align-items:center;gap:var(--sm)}
.appearance-heading{font-weight:var(--rw-weight-selected);justify-content:space-between}
#appearance-title{font-size:var(--rw-type-title);margin:0}
#appearance-more{height:var(--rw-control-small);color:var(--muted);border-radius:var(--row);gap:var(--xs)}
#appearance-close{color:var(--muted)}
#appearance-more svg{width:14px;height:14px}
#appearance-more[aria-expanded=true] svg{transform:rotate(180deg)}
.appearance-device{min-width:0;color:var(--muted)}
#appearance-agent{overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
#appearance-count{font-weight:normal;font-size:var(--note);color:var(--quiet);font-variant-numeric:tabular-nums}
.appearance-identity{margin-top:calc(-1 * var(--xs))}
#appearance-preview,#appearance-custom{width:36px;height:36px;flex:none;display:grid;place-items:center;border-radius:var(--row);background:var(--soft)}
#appearance-preview .session-symbol{width:21px;height:21px}
#appearance-preview canvas.session-symbol{width:36px;height:36px}
#appearance-name{height:36px;min-width:0;flex:1;font:inherit;font-size:var(--rw-type-body);color:inherit;background:var(--paper);border:var(--rule);border-radius:var(--field);padding-inline:var(--md)}
#appearance-name:focus{border-color:var(--ink)}
#appearance-name[aria-invalid=true]{border-color:var(--rw-color-error)}
#appearance-picker{margin-top:calc(-1 * var(--sm))}
#appearance-picker.compact{display:grid;grid-template-columns:repeat(8,minmax(0,1fr));align-items:center;gap:var(--sm)}
#appearance-picker.compact #appearance-icons,#appearance-picker.compact .appearance-files{display:contents}
#appearance-picker.compact .appearance-files span,#appearance-picker:not(.compact) #appearance-upload svg{display:none}
#appearance-picker.compact #appearance-icons button,#appearance-picker.compact #appearance-upload,#appearance-picker.compact #appearance-custom{width:100%;height:auto;aspect-ratio:1;padding:0;min-width:0}
#appearance-picker.compact #appearance-custom canvas{max-width:100%;height:auto;aspect-ratio:1}
#appearance-groups{display:grid;grid-template-columns:repeat(5,minmax(0,1fr));gap:var(--xs);padding:var(--xs);background:var(--soft);border-radius:var(--row)}
#appearance-groups button{padding:0;min-width:0;min-height:28px;color:var(--muted);font-size:var(--ui);border-radius:var(--row)}
#appearance-groups button[aria-pressed=true]{color:var(--ink);background:var(--paper);font-weight:var(--rw-weight-selected)}
#appearance-icons{display:grid;grid-template-columns:repeat(8,minmax(0,1fr));gap:var(--sm);margin-top:var(--md)}
#appearance-icons button{padding:0;aspect-ratio:1;min-width:0;color:var(--muted);background:var(--soft);border-radius:var(--row)}
#appearance-icons .session-symbol{width:18px;height:18px}
#appearance-icons button[aria-pressed=true]{color:var(--paper);background:var(--ink)}
.appearance-files{margin-top:var(--md)}
.appearance-files>span{font-size:var(--note);color:var(--muted);line-height:var(--rw-leading-note)}
#appearance-custom[hidden]{display:none}
#appearance-custom{padding:0;border:0;background:transparent}
#appearance-custom canvas.session-symbol{width:28px;height:28px}
#appearance-upload{border:var(--rule);height:var(--rw-control-normal);font:inherit;color:inherit;flex:none;padding-inline:var(--md);border-radius:var(--row)}
@media(max-width:409px){
  #appearance-picker.compact{gap:var(--xs)}
}
@media(max-width:379px){
  #appearance-icons{grid-template-columns:repeat(6,minmax(0,1fr));gap:var(--xs)}
}
#appearance-note{color:var(--rw-color-error);margin:0;overflow-wrap:anywhere}
#appearance-note:empty{display:none}
.appearance-actions{display:flex;flex:none;justify-content:flex-end;gap:var(--sm);border-top:var(--rule);padding-top:var(--md)}
.appearance-actions button{height:var(--rw-control-normal);padding-inline:var(--lg);border-radius:var(--row)}
#appearance-cancel{border:var(--rule)}
#appearance-save{background:var(--ink);color:var(--paper)}
#appearance-save:disabled{background:var(--soft);color:var(--quiet)}
@media(max-width:739px){
  #appearance-name{font-size:16px}
}

/* Phones use one navigation bar in both orientations. */
html.handset{overflow:hidden;--touch:44px;--phone-height:100dvh;--phone-top:0px}
.handset .pressing:not(:disabled){opacity:.68}
.handset body{position:fixed;inset:var(--phone-top) 0 auto;height:var(--phone-height);min-height:0;overflow:hidden}
.handset .room .room-grid{grid-template-columns:minmax(0,1fr);background:var(--paper)}
.handset .room .conversation{--inset:var(--lg);border-radius:0}
.handset .picker,.handset .room-head,.handset #rail-width{display:none}
.handset #picker-close{display:inline-flex;width:var(--touch);height:var(--touch);grid-column:3}
.handset .session-item{min-height:46px;font-size:15px;padding-left:var(--sm)}
.node-label{padding:0;gap:0;border-radius:var(--row)}
.host-fold{flex:1;min-width:0;height:var(--rw-chat-nav-height);font:inherit;justify-content:flex-start;padding-right:var(--xs);container:host-heading / inline-size}
.host-fold .host-chevron{margin-right:calc(-1 * var(--sm))}
.host-fold small{margin-left:calc(-1 * var(--xs));max-width:45%;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
/* The monitor still identifies the local host. Keep distinguishing suffixes for duplicate names. */
@container host-heading (width < 110px){.host-fold .local-tag{display:none}}
/* Draw at 14px in the 16px slot. Only the direction changes when folded. */
.host-chevron,.tree-toggle .tree-arrow{scale:.875;transform-origin:center}
.host-fold[aria-expanded=false] .host-chevron,.tree-toggle[aria-expanded=false] .tree-arrow{transform:rotate(-90deg)}
.host-folded>:not(.node-label){display:none}
/* A collapsed branch represents the selection only when it contains the current page. */
.viewing-host .node-label:has([aria-current]),
.room:not(.viewing-host,.viewing-file) .host-folded:has(.session-item[aria-current=true])>.node-label,
.room:not(.viewing-host,.viewing-file) .group-head.has-current,
.viewing-file .host-folded:has(.project-leaf[aria-current])>.node-label,
.viewing-file .project-head:has(+ .group-children[hidden] .project-leaf[aria-current]){
  background:var(--selected);--more-opacity:1;--more-events:auto
}
.host-link{flex:1;min-width:0;min-height:var(--touch,var(--rw-chat-nav-height));padding-inline:var(--sm);font:inherit;justify-content:start}
@media(hover:hover) and (pointer:fine){
  html:not(.handset) .node-label .host-more:enabled:hover,html:not(.handset) .group-more:enabled:hover{background:var(--selected);color:var(--ink)}
}
.handset .host-link svg:last-child{width:14px;height:14px;color:var(--quiet)}
:where(html:not(.handset)) .host-link:is(:active,:focus-visible){background:var(--over)}
html:not(.handset) .host-more{margin-right:var(--xs)}
/* The disclosure arrow occupies the inset before a session or file icon. */
html:not(.handset) #session-list{container-type:inline-size;--icon-inset:calc(var(--rw-chat-nav-indent) - var(--rw-control-icon))}
.session-group,.project-tree{--step:clamp(12px,8cqi,16px)}
.tree-toggle,.group-empty,.session-group .session-item,.project-children{--indent:min(calc(var(--level) * var(--step)),max(24px,100cqi - 136px))}
html:not(.handset) .session-item,.project-leaf{padding-left:calc(var(--icon-inset) + var(--indent,0px))}
.group-head,.project-row{position:relative;display:flex;align-items:center;border-radius:var(--row)}
.tree-toggle{justify-content:flex-start;width:100%;min-width:0;gap:var(--xs);padding:0 var(--sm) 0 var(--indent);min-height:var(--rw-chat-nav-height);font-weight:var(--rw-weight-group);color:var(--ink);border-radius:var(--row)}
.tree-toggle .tree-arrow{margin-right:calc(-1 * var(--xs));color:var(--muted)}
.tree-toggle .session-symbol{color:var(--muted);margin-right:calc(var(--sm) - var(--xs))}
html:not(.handset) .group-toggle:has(+ .group-more){padding-right:calc(var(--rw-control-small) + var(--sm))}
.group-more{top:50%;transform:translateY(-50%)}
.group-head:has(.group-more):hover,.group-head:has(.group-more[aria-expanded=true]){background:var(--over)}
.group-empty{font-size:var(--note);color:var(--quiet);padding:var(--xs) 0 var(--sm) calc(var(--lg) + var(--indent))}
#session-list button[draggable=true]{cursor:grab;user-select:none}
#session-list button[draggable=true]:active{cursor:grabbing}
#session-list .drag-source{opacity:.45}
#session-list.sorting :is(.group-more,.host-more,.session-more){visibility:hidden}
#session-list [data-drop=inside]{background:var(--selected);box-shadow:inset 0 0 0 1px var(--muted);border-radius:var(--row)}
#session-list [data-drop=inside] button{background:none}
#session-list [data-drop]{position:relative}
#session-list :is([data-drop=before],[data-drop=after])::after{
  content:"";position:absolute;pointer-events:none;left:var(--drop-start);right:var(--xs);height:2px;background:var(--ink);border-radius:1px;z-index:2
}
#session-list :is([data-drop=before],[data-drop=after])::before{
  content:"";position:absolute;pointer-events:none;left:calc(var(--drop-start) - 3px);width:6px;height:6px;background:var(--ink);border-radius:50%;z-index:2
}
#session-list [data-drop=before]::before{top:-3px}
#session-list [data-drop=before]::after{top:-1px}
#session-list [data-drop=after]::before{bottom:-3px}
#session-list [data-drop=after]::after{bottom:-1px}
#group-menu{width:max(154px,11em)}
#group-menu [data-command=rename-group]{margin-top:var(--xs)}
#group-menu [data-command=session]:not([hidden])~[data-command=host-status]{position:relative;margin-top:var(--sm)}
#group-menu [data-command=session]:not([hidden])~[data-command=host-status]::before{content:"";position:absolute;inset-inline:var(--sm);top:calc(-1 * var(--xs));border-top:var(--rule)}
#group-dialog{width:min(372px,calc(100% - var(--xxl)));padding:var(--xl)}
#group-form{display:flex;flex-direction:column;gap:var(--md);min-width:0;font-size:var(--ui)}
#group-path,#group-message{color:var(--muted);font-size:var(--ui);line-height:var(--rw-leading-ui);overflow-wrap:anywhere}
#group-path{margin-top:calc(-1 * var(--xs));max-height:18dvh;overflow:auto}
#group-field{display:grid;gap:var(--sm);font-size:var(--note);color:var(--muted)}
#group-name{width:100%;min-width:0;border:1px solid var(--edge);border-radius:var(--field);padding:var(--sm) var(--md);font-size:var(--ui);color:var(--ink)}
#group-destinations{min-width:0;margin:0;padding:var(--xs);border:var(--rule);border-radius:var(--field);max-height:40dvh;overflow:auto;overscroll-behavior:contain;scrollbar-width:thin}
.destination{position:relative;display:flex;align-items:center;gap:var(--sm);min-height:var(--rw-control-normal);border-radius:var(--row);padding:var(--xs) var(--sm) var(--xs) calc(var(--sm) + min(32%,var(--level) * var(--lg)));cursor:pointer;color:var(--muted)}
.destination span{overflow-wrap:anywhere;min-width:0}
.destination input{position:absolute;width:1px;height:1px;opacity:0}
.destination svg:last-child{margin-left:auto;visibility:hidden}
.destination:hover{background:var(--over)}
.destination:has(:checked){background:var(--selected);color:var(--ink)}
.destination:has(:checked) svg:last-child{visibility:visible}
.destination:has(:focus-visible){outline:1px solid var(--rw-color-focus);outline-offset:-1px}
#group-form>div{display:flex;justify-content:flex-end;gap:var(--sm);margin-top:var(--xs)}
#group-form button{height:var(--rw-control-normal);padding-inline:var(--lg);border:var(--rule)}
#group-save:enabled{color:var(--paper);background:var(--ink)}
.viewing-host .session-item[aria-current=true]:not(:hover){background:none;color:var(--muted);font-weight:var(--rw-weight-ui)}
.handset .host-more{width:var(--touch);height:var(--touch)}
.handset #appearance-name{height:40px;font-size:16px}
.handset .appearance-actions button{min-height:var(--touch)}
.handset.short-view #appearance-body{gap:var(--sm);padding-block:var(--sm)}
.handset.short-view .appearance-actions{padding-top:var(--sm)}
.handset #session-list{flex:1 1 auto;min-height:0;padding:var(--xs) 0;scrollbar-width:none}
.handset #session-list::-webkit-scrollbar{display:none;width:0;height:0}
.handset #session-list button:focus-visible{outline-offset:-2px}
.handset .session-row.selected{background:var(--rw-chat-nav-fill);border-radius:var(--row)}
.handset .session-row .session-item{flex:1;padding-right:var(--xs)}
.handset .session-more{
  position:static;flex:none;width:var(--touch);height:var(--touch);opacity:1;pointer-events:auto;color:var(--quiet)
}
.handset .session-more[aria-expanded=true]{background:none}
.handset #archive-open,.handset #archive-back{
  flex:none;width:100%;margin:0;min-height:var(--touch);font-size:var(--rw-type-body);
  padding-inline:var(--sm);border-radius:0
}
.handset #archive-open{border-top:var(--rule);color:var(--muted)}
.handset #archive-back{border-bottom:var(--rule)}
.handset #archive-notice{
  flex:none;min-height:var(--touch);margin:0;padding:0 var(--md);
  background:var(--soft);color:var(--ink);font-size:var(--rw-type-body)
}
.handset .room>#archive-notice{margin:0 var(--md) max(var(--sm),env(safe-area-inset-bottom))}
.handset #archive-undo,.handset #archive-restore{min-height:var(--touch);min-width:var(--touch)}
.handset :is(#archive-menu,#group-menu){position:static;width:100%;box-shadow:none;border:0;max-height:none;padding:var(--xs) 0}
.handset :is(#archive-menu,#group-menu) button{min-height:48px;gap:var(--md);font-size:15px}
.handset :is(#archive-menu,#group-menu) svg{width:19px;height:19px}
#session-actions-title{grid-column:2;white-space:nowrap;text-overflow:ellipsis;overflow:hidden;text-align:center;outline:none}
.handset #caption,.handset .file-head{height:48px;gap:var(--xs);background:var(--paper);margin:0;padding:0 var(--xs);border-bottom:var(--rule)}
.handset #phone-more{min-width:var(--touch);height:var(--touch);color:var(--ink);font-size:var(--rw-type-body)}
#phone-caption{display:contents}
#phone-caption>.brand-icon{flex:none;margin-left:var(--sm)}
/* Keep the mark and chevron visible while the two names truncate independently. */
#phone-caption h1{
  min-width:0;flex:1;display:grid;grid-template-columns:minmax(var(--touch),max-content) minmax(0,max-content);
  align-items:center;justify-content:start
}
#phone-session,#phone-host-open{min-width:0;height:var(--touch);padding-inline:var(--xs);color:var(--ink)}
#phone-session{gap:6px;justify-content:start}
#phone-session .session-chevron{width:14px;height:14px;color:var(--quiet)}
#phone-host-open{min-width:var(--touch);justify-content:start}
#phone-name,#phone-agent{min-width:0;white-space:nowrap;text-overflow:ellipsis;overflow:hidden;text-align:left}
#phone-name{font-size:var(--rw-type-title);font-weight:var(--rw-weight-title);line-height:var(--rw-leading-title)}
#phone-agent{border-left:1px solid var(--rw-color-outline);padding-left:var(--sm);font-size:var(--ui);line-height:16px;color:var(--quiet);font-weight:var(--rw-weight-ui)}

/* A modal blocks interaction, but a short sheet may leave the scroller behind it active. */
html.handset:has(dialog[open]){overscroll-behavior:none}
.handset:has(dialog[open]) :is(#phone-home,#history,#welcome,#phone-steps,#queue-rows,#room-warning,#question,#mixed-editor){
  overflow:hidden
}
/* The host, appearance and row action sheets can open over another sheet. */
.handset:has(:is(#host-dialog,#appearance-dialog,#session-actions,#group-dialog,#project-dialog,#dm-dialog)[open]) :is(#phone-picker #session-list,#phone-sheet .sheet-body,#phone-picker #dm-list){
  overflow:hidden
}
.handset dialog[open],.handset dialog[open] :is(.sheet-body,#session-list,#archive-menu){overscroll-behavior:none}
.handset dialog::backdrop{touch-action:pinch-zoom}

/* The session picker shares the bottom edge, insets and backdrop of model settings. */
#phone-sheet[open],#phone-picker[open],#session-actions[open],.handset :is(#host-dialog,#appearance-dialog,#group-dialog,#project-dialog)[open]{
  display:flex;flex-direction:column;position:fixed;inset:auto 0 max(0px,calc(100% - var(--phone-top) - var(--phone-height)));
  width:min(100%,540px);max-width:100%;max-height:calc(var(--phone-height) - env(safe-area-inset-top) - 12px);
  box-sizing:border-box;margin:0 auto;overflow:hidden;padding:0 max(var(--md),env(safe-area-inset-right)) max(var(--md),env(safe-area-inset-bottom)) max(var(--md),env(safe-area-inset-left));
  border-radius:22px 22px 0 0;box-shadow:0 -6px 30px #0001
}
#phone-sheet::backdrop,#phone-picker::backdrop,#session-actions::backdrop,#host-dialog::backdrop,.handset :is(#appearance-dialog,#group-dialog,#project-dialog)::backdrop{background:rgba(0,0,0,.28)}
#phone-picker[open]{max-height:calc(var(--phone-height) * .78)}
@keyframes show-picker{from{transform:translateY(100%)}}
@media(prefers-reduced-motion:no-preference){
  #phone-picker[open]{animation:show-picker .18s ease-out}
}
.sheet-head{display:grid;flex:none;grid-template-columns:var(--touch) minmax(0,1fr) var(--touch);align-items:center;min-height:56px;border-bottom:var(--rule)}
#sheet-title,#picker-title,#host-title,#appearance-title{grid-column:2;text-align:center;outline:none}
#sheet-close,#host-close,#appearance-close{grid-column:3}
.sheet-head button{width:var(--touch);height:var(--touch);border-radius:50%}
.sheet-head svg:not(.art){width:20px;height:20px}
.sheet-body{overflow:auto;overscroll-behavior:contain;padding-block:var(--xs);min-height:0}
.sheet-identity{display:grid;gap:3px;overflow-wrap:anywhere;padding:var(--md);border-bottom:var(--rule)}
.sheet-identity strong{font-size:var(--rw-type-title)}
#sheet-host-open{min-height:var(--touch);min-width:0;white-space:normal;text-align:left;justify-content:space-between;color:var(--quiet)}
#sheet-host-open svg{width:14px;height:14px}
.sheet-identity span,#phone-actions p{font-size:var(--ui);color:var(--quiet);line-height:var(--rw-leading-ui)}
#phone-actions p{padding:var(--sm) var(--md);border-top:var(--rule);margin-top:var(--xs)}
#phone-actions button{display:flex;width:100%;min-height:48px;gap:var(--md);align-items:center;justify-content:start;padding:var(--sm) var(--md);font-size:15px;border:none}
#phone-actions button svg{width:19px;height:19px}
#phone-actions #toggle-pause.resume:enabled{background:transparent;color:var(--ink)}
#phone-info #session-control{max-width:none;width:100%}
#phone-info .session-strip{height:auto;display:block}
#phone-info .session-strip button{height:auto;min-height:52px;width:100%;padding:var(--md);font-size:15px;white-space:normal;justify-content:start;text-align:left}
#phone-info #model{display:grid;grid-template-columns:auto minmax(0,1fr) auto;gap:6px var(--md);overflow-wrap:anywhere}
#phone-info #model-title{grid-column:1/3;max-width:none;white-space:normal;overflow:visible;font-size:var(--rw-type-title)}
#phone-info #model i{display:none}
#phone-info #model #effort,#phone-info #fast{font-size:var(--ui);max-width:none;color:var(--muted)}
#phone-info #effort::before{content:"思考强度 ";color:var(--quiet)}
#phone-info #model .arrow{grid-column:3;grid-row:1/3}
#phone-info .arrow{transform:rotate(-90deg)}
#phone-info #usage{border-top:var(--rule);border-radius:0;gap:var(--sm)}
#phone-info #percent{margin-left:auto;font-variant-numeric:tabular-nums}
#phone-sheet[data-panel] :is(.sheet-identity,.session-strip){display:none}
#phone-sheet .flyout{position:static;width:100%;max-width:none;box-shadow:none;border:none;padding:0;overflow:visible;max-height:none}
#phone-sheet .flyout button{min-height:46px;font-size:15px;gap:var(--sm);padding-inline:var(--sm);white-space:normal}
#phone-sheet .flyout button span{max-width:60%;white-space:normal;overflow-wrap:anywhere}
#phone-sheet .flyout .option-list{max-height:none;overflow:visible}
#phone-sheet #back-options{display:none}
#phone-sheet .flyout .panel-actions button{font-size:var(--rw-type-body);min-height:var(--touch);padding-inline:var(--md);white-space:nowrap}
#phone-sheet #reset-options{padding-inline:var(--xs);gap:var(--xs)}
#phone-sheet #usage-panel p{min-height:var(--touch);font-size:var(--rw-type-body)}
#phone-sheet #usage-panel #used-count,#phone-sheet #usage-panel #window-count{color:var(--ink)}

/* A desktop host replaces the conversation pane without covering the sidebar. */
.conversation #host-dialog[open]{
  position:absolute;inset:0;z-index:4;display:flex;flex-direction:column;width:100%;height:100%;
  max-height:none;max-width:none;overflow:hidden;padding:0;margin:0;box-shadow:none;border-radius:inherit
}
.conversation #host-dialog .sheet-head{
  display:flex;gap:var(--sm);min-height:var(--rw-chat-header);margin-inline:var(--rw-chat-gutter)
}
.conversation #host-title{flex:none}
.conversation #host-title::after{content:"/";margin-left:var(--sm);font-weight:400;color:var(--quiet)}
.conversation #host-close{display:none}
.conversation #host-dialog .host-identity{display:flex;min-width:0;flex:1;padding:0;border:0;font-size:var(--note)}
.conversation #host-dialog #host-name{overflow:hidden;white-space:nowrap;text-overflow:ellipsis}
.conversation #host-dialog #host-version{margin-left:auto;white-space:nowrap}
.conversation #host-dialog #host-state{order:1;flex:none;align-self:center}
.conversation #host-dialog #host-body{flex:1;padding:0 var(--inset) var(--lg)}
.conversation #host-charts{gap:var(--xxl)}
.conversation #host-charts svg{height:clamp(86px,21dvh,172px)}
.conversation #host-disks,.conversation #host-quota{padding-top:var(--xl);margin-top:var(--xl)}
#host-foot{margin-inline:var(--inset);padding-block:var(--md);border-top:var(--rule);text-align:right}
#host-back{height:var(--rw-control-normal);border:var(--rule);padding-inline:var(--md);color:var(--muted)}
@container status (width < 480px){
  .conversation #host-dialog .sheet-head{margin-inline:var(--md);gap:var(--xs)}
  .conversation #host-title,.conversation #host-dialog #host-name{font-size:var(--ui)}
  .conversation #host-dialog #host-version{white-space:normal;max-width:100px;text-align:right;line-height:1.3}
  .conversation #host-charts{gap:var(--sm)}
}

/* Host samples use the same grayscale charts and capacity bars as the desktop agent. */
#host-body{padding:0 var(--sm) var(--lg);font-size:var(--ui);font-variant-numeric:tabular-nums}
.host-identity{display:grid;grid-template-columns:minmax(0,1fr) auto;align-items:center;gap:var(--xs) var(--sm);padding-block:var(--lg);border-bottom:var(--rule)}
#host-name{font-size:var(--rw-type-title);overflow-wrap:anywhere}
#host-state{display:flex;gap:6px;align-items:center;align-self:start;line-height:var(--rw-leading-title);color:var(--muted)}
#host-state[data-online]::before{content:"";width:7px;height:7px;border-radius:50%;background:var(--ink)}
#host-version{grid-column:1/-1;color:var(--quiet)}
#host-note{padding-block:var(--xl);text-align:center;color:var(--muted)}
#host-resources h3{font-size:var(--rw-type-body);margin-block:var(--lg) var(--sm)}
#host-charts{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:var(--lg)}
#host-charts svg{width:100%;height:clamp(74px,13dvh,115px);display:block;color:var(--rw-base-graphite)}
.host-row{display:flex;align-items:baseline;flex-wrap:wrap;gap:var(--xs) var(--sm);color:var(--muted)}
.host-row>:first-child{margin-right:auto}
#host-charts strong:last-child,#host-quota strong:last-child{font-size:var(--rw-type-title)}
.host-detail{font-size:var(--note);color:var(--quiet);line-height:var(--rw-leading-note);min-height:var(--rw-leading-note)}
#host-disks,#host-quota{border-top:var(--rule);padding-top:var(--lg);margin-top:var(--lg);display:grid;gap:var(--lg)}
#host-quota{gap:var(--sm)}
#host-quota strong:first-child{font-size:var(--rw-type-body)}
#host-disks .host-row{margin-bottom:var(--xs)}
.host-bar{height:6px;background:var(--over);border-radius:3px;overflow:hidden}
.host-bar>span{display:block;height:100%;border-radius:inherit;background:var(--rw-base-graphite)}

/* The status text separates attachments from the adjacent mic and send buttons. */
.handset .compose{width:min(var(--rw-chat-column),calc(100% - 2 * var(--md)));position:relative;padding-bottom:max(var(--xs),env(safe-area-inset-bottom))}
.handset .writebox{
  min-height:0;max-height:none;gap:var(--xs);border-radius:22px;
  padding:22px var(--xs) var(--xs);box-shadow:0 1px 5px #0000000a
}
/* Give the centered handle a larger hit area without covering the editable line. */
.handset #show-calls{width:96px;height:28px;left:50%;top:-6px;transform:translateX(-50%)}
.handset #show-calls[aria-expanded=true]{visibility:hidden}
.handset #question{font-size:16px;line-height:23px;min-height:23px;max-height:clamp(23px,calc(var(--phone-height) * .22),115px);padding:0 var(--md);overflow-y:auto}
.handset .send-row{gap:var(--xs)}
.handset .media-tool,.handset #send{flex:none;width:var(--touch);height:var(--touch);border-radius:50%}
.handset .media-tool svg:not(.art){width:22px;height:22px}
.handset #send-note{margin:0;flex:1;text-align:center}
.handset #send svg:not(.art){width:21px;height:21px}
#phone-processing{
  --strip:38px;--step:34px;margin-bottom:var(--sm);border-radius:var(--field);
  background:var(--rail);color:var(--ink);font-size:var(--ui)
}
#phone-processing button{outline-offset:-2px}
#phone-progress,.step-title,.step-row{display:flex;align-items:center;min-width:0}
#phone-progress{height:var(--strip);border-radius:var(--row)}
#phone-progress.expanded{background:var(--over)}
#phone-progress-toggle{
  flex:1;min-width:0;height:100%;padding:0 var(--sm);color:var(--ink);
  font-weight:var(--rw-weight-ui);border-radius:var(--row)
}
#phone-headline{flex:1;min-width:0;position:relative;height:100%;overflow:hidden;text-align:left}
.step-title{position:absolute;inset:0;gap:var(--sm)}
.step-title span,.step-name{min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.step-title .warning-icon{margin-right:0}
@media(prefers-reduced-motion:no-preference){
  .step-in{animation:step-enter .22s ease-in-out}
  .step-out{animation:step-exit .22s ease-in-out forwards}
  @keyframes step-enter{from{transform:translateY(100%)}}
  @keyframes step-exit{to{transform:translateY(-100%)}}
}
#phone-elapsed,.step-duration{color:var(--muted);font-size:var(--note);font-variant-numeric:tabular-nums;flex:none}
#phone-elapsed{font-family:var(--rw-font-mono)}
#phone-latest,.phone-cancel{font-size:var(--note);flex:none;height:var(--strip,38px);gap:var(--xs);padding-inline:var(--sm)}
#phone-latest{color:var(--rw-color-active)}
.phone-cancel{min-width:82px;border:1px solid var(--edge);background:var(--paper);color:var(--ink);border-radius:var(--row)}
.phone-cancel:disabled{color:var(--muted)}
.phone-cancel:enabled::before{content:"";width:9px;height:9px;background:currentColor;border-radius:2px}
.call-entry .phone-cancel{float:right;margin-left:var(--sm)}
.call-entry{display:flow-root}
.cancel-info{display:block;text-align:right;color:var(--quiet);font-size:var(--note)}
.mine .cancelled{margin-left:var(--sm)}
#phone-steps{
  position:relative;overflow:auto;overflow-anchor:none;overscroll-behavior:contain;scrollbar-width:thin;
  max-height:calc(5 * var(--step));
  outline-offset:-2px
}
#phone-steps .step-row{
  width:100%;height:var(--step);padding:0 var(--sm);gap:var(--sm);justify-content:flex-start;
  font-size:var(--ui);font-weight:var(--rw-weight-ui);color:var(--text);border-radius:var(--row)
}
#phone-steps .nested{padding-left:var(--xxl)}
.step-duration{margin-left:auto}
.step-title svg,.step-row svg{flex:none;width:16px;height:16px}
.step-row svg{color:var(--quiet)}
.step-row .step-arrow,.step-row .spinner:not(.art){width:12px;height:12px}
#phone-steps .running{color:var(--rw-color-active)}
#phone-steps .failed{color:var(--rw-color-error)}
#phone-steps :is(.stopped,.omitted){color:var(--quiet)}
#phone-steps :is(.failed,.stopped,.running) :is(svg,.step-duration){color:inherit}
#phone-steps .omitted{font-size:var(--note)}
#phone-config{display:flex;align-items:center;gap:var(--sm);margin-inline:var(--xs)}
#phone-config button{min-width:0;gap:var(--xs);padding-inline:var(--xs);height:40px;color:var(--muted);font-size:var(--ui);font-weight:var(--rw-weight-ui)}
#phone-model-name{min-width:0;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;color:var(--rw-base-graphite);font-weight:var(--rw-weight-selected)}
#phone-effort{max-width:6em;overflow:hidden;text-overflow:ellipsis;flex:none;color:var(--quiet)}
#phone-fast{display:inline-flex;align-items:center;flex:none;gap:var(--sm);margin-left:var(--xs);color:var(--ink);font-weight:var(--rw-weight-selected)}
#phone-fast::before{content:"";width:var(--rw-control-stroke);height:12px;background:var(--rw-color-outline)}
#phone-config #phone-usage{flex:none;margin-left:auto;font-variant-numeric:tabular-nums}
#phone-config #phone-usage.nearly-full{color:#a65b16}
.handset #room-warning{max-height:max(36px,calc(var(--phone-height) * .2));overflow:auto}
.handset #call-queue{position:absolute;bottom:100%;left:0;right:0;box-shadow:var(--elevation);z-index:1}
.handset #queue-rows{max-height:min(calc(var(--phone-height) * .35),320px)}
.handset #hide-calls{height:32px}
.handset.short-view #welcome{justify-content:safe center;overflow-y:auto;padding-block:var(--xs)}
.handset.short-view #welcome .room-icon{display:none}
/* Dock below the header when a multiline draft or a keyboard leaves little room above the composer. */
.handset.short-view #call-queue{
  position:fixed;top:calc(var(--phone-top) + env(safe-area-inset-top) + 52px);bottom:auto;
  left:max(var(--md),env(safe-area-inset-left));right:max(var(--md),env(safe-area-inset-right));
  margin-inline:auto;max-width:var(--rw-chat-column)
}
.handset.short-view #queue-rows{max-height:clamp(48px,calc(var(--phone-height) - 286px),150px)}
.handset.short-view #hide-calls{height:40px;position:absolute;inset:0 0 auto}
.handset.short-view #call-queue h3{height:40px;padding-block:9px}
.handset.short-view #phone-config button{height:32px}
.handset.short-view #phone-processing{--strip:32px;--step:30px;margin-bottom:var(--xs)}
.handset.short-view #question{max-height:clamp(23px,calc(var(--phone-height) - 242px),92px)}
.handset.keyboard .compose{padding-bottom:var(--xs)}
@media(max-width:350px){
  #phone-progress-toggle{gap:var(--xs);padding-inline:6px}
  #phone-latest,.phone-cancel{padding-inline:var(--xs)}
  .phone-cancel{min-width:72px}
  #phone-sheet .flyout .panel-actions button{padding-inline:var(--sm)}
  #phone-config{gap:var(--xs);margin-inline:0}
  #phone-config button{font-size:var(--note)}
}

/* Shared inline draft, playback and recorder. Desktop keeps the compact tool row. */
.media-tool:enabled{cursor:pointer;color:var(--muted)}
html:not(.handset) .writebox{--touch:var(--rw-control-small);gap:10px}
html:not(.handset) #mixed-editor{padding-inline:var(--sm)}
html:not(.handset) #mixed-editor .sent-part{min-height:24px;font-size:var(--ui);border-radius:var(--row)}
html:not(.handset) #mixed-editor .drop-part{width:23px;height:23px}
html:not(.handset) #recorder button svg{width:18px;height:18px}
html:not(.handset) #phone-processing{--strip:28px;--step:28px}
html:not(.handset) .phone-cancel{height:28px;min-width:92px}
html:not(.handset) .call-empty:only-child{text-align:center;padding-block:var(--xl)}
html:not(.handset) .history{padding-top:var(--lg)}
@media(max-height:540px){
  html:not(.handset) #mixed-editor{max-height:clamp(30px,calc(30dvh - 72px),78px)}
  html:not(.handset) .history{padding-top:var(--sm)}
}
:where(html:not(.handset)) .media-tool:active,:where(html:not(.handset)) #recorder button:active{background:var(--soft)}
.handset .recording .send-row,.recording .send-row>:not(#attach,#recorder){display:none}
html:not(.handset) .recording .send-row{gap:var(--xs)}
html:not(.handset) #recorder{flex:1;min-width:0;gap:var(--xs)}
html:not(.handset) #voice-clock{font-size:var(--ui);padding-left:0}
html:not(.handset) .recording #recorder button{color:var(--muted);border-radius:var(--row)}
html:not(.handset) .recording #recorder #finish-voice{color:var(--rw-color-error)}
#mixed-editor{
  min-width:0;width:100%;font:inherit;line-height:var(--rw-leading-body);min-height:var(--rw-leading-body);
  max-height:calc(var(--rw-chat-composer-max) - 72px);overflow-y:auto;
  color:var(--ink);outline:none;padding:0 var(--md);white-space:pre-wrap;overflow-wrap:anywhere;
  -webkit-user-select:text;user-select:text;caret-color:var(--ink)
}
.handset #mixed-editor{font-size:16px;line-height:23px;min-height:23px;max-height:clamp(30px,calc(var(--phone-height)*.22),115px)}
.handset.short-view #mixed-editor{max-height:clamp(30px,calc(var(--phone-height) - 242px),92px)}
#mixed-editor .sent-part,.handset .mine .sent-part{
  display:inline-flex;align-items:center;vertical-align:middle;max-width:calc(100% - 4px);
  border-radius:9px;gap:4px;margin:1px 2px;padding:0 8px;min-height:26px;
  font:500 14px/20px var(--rw-font-ui);white-space:nowrap;color:var(--ink);background:var(--selected);
  -webkit-touch-callout:none;-webkit-user-select:none;user-select:none
}
.sent-part[role=button]{cursor:pointer;touch-action:manipulation}
:where(html:not(.handset)) .sent-part[role=button]:active{background:var(--edge)}
.sent-part .sent-icon{width:16px;height:16px}
#mixed-editor .sent-part{padding-right:0;min-height:30px}
#mixed-editor[contenteditable=false] .drop-part{opacity:.45}
#room-warning a{font-weight:500;text-decoration:underline;color:var(--ink)}
#voice-levels i{transition:height 90ms linear}
.drop-part{display:grid;place-items:center;padding:0;width:30px;height:30px;flex:none;color:var(--muted);border-radius:8px}
.drop-part svg{width:15px;height:15px}
#recorder{display:flex;gap:2px;align-items:center;height:var(--touch);color:var(--muted)}
#recorder button{display:grid;place-items:center;width:var(--touch);height:var(--touch);border-radius:50%;flex:none}
#recorder button svg{width:22px;height:22px}
#voice-clock{padding-left:var(--sm);font:500 14px/20px var(--rw-font-ui);font-variant-numeric:tabular-nums;white-space:nowrap}
#recorder:not(.paused) #voice-clock,#finish-voice{color:var(--rw-color-error)}
#voice-levels{display:flex;align-items:center;justify-content:flex-end;gap:2px;min-width:0;overflow:hidden;margin:0 7px}
#voice-levels i{background:var(--muted);border-radius:4px;flex:0 0 3px;height:3px}
#discard-voice{margin-left:auto}
.voice-retry{display:flex;align-items:center;justify-content:flex-end;gap:6px;color:var(--muted);font-size:var(--note)}
.voice-retry button{padding:6px 9px;border-radius:9px;background:var(--paper);color:var(--ink);font-weight:500}

/* The phone landing page scrolls as a single surface, including the illustration. */
.at-home #caption,.at-home .room-grid{display:none}
#phone-home{
  flex:1;display:flex;flex-direction:column;overflow:auto;overscroll-behavior:contain;scrollbar-width:none;
  background:var(--paper);--side:clamp(18px,5.6vw,32px)
}
#phone-home::-webkit-scrollbar{display:none}
#home-intro{flex:none;text-align:center;padding-bottom:clamp(20px,3.6dvh,42px)}
#home-intro header{display:flex;justify-content:space-between;align-items:center;padding:0 var(--side);height:clamp(52px,7.5dvh,76px)}
#home-intro h1{display:flex}
#home-intro .wordmark{width:78px;height:auto}
#home-intro [data-web-logout]{order:1;min-height:var(--touch);color:var(--muted);font-size:12px}
#home-intro #install{min-height:var(--touch);color:var(--muted);font-size:12px;gap:6px}
#home-intro #install svg{width:16px;height:16px}
#home-orbit{
  height:clamp(160px,min(65vw,31dvh),320px);position:relative;display:grid;place-items:center;
  pointer-events:none;overflow:hidden;
  mask-image:linear-gradient(transparent,#000 12%,#000 88%,transparent)
}
#home-orbit canvas,#home-signals{position:absolute;inset:0;width:100%;height:100%}
#home-orbit .art{position:relative;height:21%;width:auto;aspect-ratio:1}
@keyframes transmit{0%{offset-distance:0%;opacity:0}14%,66%{opacity:1}88%,100%{offset-distance:100%;opacity:0}}
@media(prefers-reduced-motion:no-preference){
  @supports (offset-path:path("M0 0L1 1")){
    #home-signals i{
      position:absolute;left:0;top:0;width:32px;height:1.4px;border-radius:50%;
      background:linear-gradient(90deg,transparent,#178fce 80%,#054995);
      animation:transmit 7.5s linear infinite
    }
    #home-signals i::after{content:"";position:absolute;right:0;top:-1.5px;width:4.5px;height:4.5px;background:#0068ae;border-radius:50%;box-shadow:0 0 0 1px white,0 0 8px 2px #4ecfff9e}
  }
}
#home-verse{
  margin:clamp(8px,2dvh,24px) 0 10px;font:400 clamp(21px,6.1vw,30px)/1.5 "Songti SC","Noto Serif CJK SC",serif;
  letter-spacing:.2em;padding-left:.2em;color:var(--ink)
}
#home-status{
  display:flex;align-items:center;justify-content:center;gap:8px;font-size:13px;font-variant-numeric:tabular-nums;
  color:var(--quiet);letter-spacing:.04em
}
#home-status::before{content:"";height:6px;width:6px;background:currentColor;border-radius:50%}
#home-status[data-online]::before{background:var(--rw-color-active)}
#home-directory{
  flex:1 0 auto;background:var(--paper);border-top:var(--rule);box-shadow:0 -6px 26px #00000008;
  border-radius:26px 26px 0 0;padding:10px var(--side) max(24px,env(safe-area-inset-bottom));
}
#home-directory #session-list{overflow:visible;padding:0}
#home-directory .agent-block+.agent-block{border-top:1px solid var(--line);margin-top:12px;padding-top:12px}
#home-directory .node-label{color:var(--muted);height:46px;letter-spacing:.02em}
#home-directory .host-link{padding:0}
#home-directory .host-link svg:first-child{width:18px;height:18px}
#home-directory .host-more,#home-directory .session-more{margin-right:-9px}
#home-directory #archive-open{margin-top:12px;padding-inline:0}
#home-directory #archive-back{padding-inline:0}
#home-directory .session-item{padding:0;min-height:52px;font-weight:400;color:var(--ink);gap:12px;font-size:16px}
#home-directory .session-symbol{width:30px;height:30px;border-radius:9px}
#home-directory svg.session-symbol{padding:6px;color:var(--muted);background:var(--soft)}
#home-directory .directory-note{padding-block:32px;text-align:center}
@media(orientation:landscape) and (max-height:600px){
  #phone-home{display:grid;grid-template-columns:42% minmax(0,1fr)}
  #home-intro{position:sticky;top:0;align-self:start}
  #home-orbit{height:clamp(120px,52dvh,212px)}
  #home-intro .wordmark{width:61px}
  #home-verse{font-size:19px}
  #home-directory{border-radius:22px 0 0 22px;border:0;border-left:var(--rule);box-shadow:-6px 0 26px #00000008}
}

/* Read-only project directory picker and metadata tree. */
#project-dialog{width:min(440px,calc(100% - var(--xxl)));max-height:calc(100dvh - var(--xxl));padding:var(--xl);font-size:var(--ui);overflow:hidden}
#project-dialog[open]{display:flex;flex-direction:column}
#project-form{min-width:0;min-height:0;display:flex;flex-direction:column;gap:var(--sm)}
#project-form>:not(#project-body){flex:none}
#project-body{
  display:grid;grid-template-columns:minmax(0,1fr);grid-auto-rows:max-content;align-content:start;gap:var(--sm);
  margin:calc(-1 * var(--xs)) calc(-1 * var(--sm));padding:var(--xs) var(--sm);
  overflow-x:hidden;scroll-padding-block:var(--sm);overflow-anchor:none;scrollbar-gutter:stable
}
/* Keep the outer card still. Match the sidebar in both the form and the directory list. */
html:not(.handset) :is(#project-body,#project-choices,#appearance-body){
  scrollbar-width:thin;scrollbar-color:var(--edge) transparent
}
@supports selector(::-webkit-scrollbar){
  @media (forced-colors:none){
    html:not(.handset) :is(#project-body,#project-choices,#appearance-body){scrollbar-width:auto;scrollbar-color:auto}
    html:not(.handset) :is(#project-body,#project-choices,#appearance-body)::-webkit-scrollbar{width:8px;height:8px;background:transparent}
    html:not(.handset) :is(#project-body,#project-choices,#appearance-body)::-webkit-scrollbar-thumb{
      border:1px solid transparent;border-radius:var(--row);background:var(--edge);background-clip:padding-box
    }
    html:not(.handset) :is(#project-body,#project-choices,#appearance-body)::-webkit-scrollbar-thumb:hover{background-color:var(--quiet)}
    html:not(.handset) :is(#project-body,#project-choices,#appearance-body)::-webkit-scrollbar-button{display:none;width:0;height:0}
  }
}
@media(max-height:540px){
  #project-dialog{max-height:calc(100dvh - var(--md));padding-block:var(--md)}
  #project-host{white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
}
#project-form h2{font-size:var(--rw-type-body);font-weight:var(--rw-weight-group)}
#project-host{color:var(--muted);font-size:var(--ui);margin-top:var(--xs);overflow-wrap:anywhere}
#project-name-label,#project-directory label,#project-icon-label{font-size:var(--note);color:var(--muted)}
#project-name-label,#project-directory,.project-identity:has(#project-current:not([hidden])){margin-top:var(--sm)}
#project-form input:not([type=radio]){min-width:0;padding:var(--sm) var(--md);font-size:var(--ui);border:1px solid var(--edge);border-radius:var(--field);color:var(--ink)}
.project-identity,.project-icon-heading,.project-upload-row{display:flex;align-items:center;gap:var(--sm)}
#project-name{flex:1;height:36px}
#project-current{font-weight:var(--rw-weight-group);overflow-wrap:anywhere;font-size:var(--rw-type-body)}
#project-preview,#project-photo{display:grid;place-items:center;flex:none;width:36px;height:36px;border-radius:var(--row);background:var(--soft)}
#project-dialog #project-preview svg{width:21px;height:21px}
#project-dialog #project-preview canvas{width:36px;height:36px}
#project-icons,#project-directory{display:flex;flex-direction:column;gap:var(--sm);min-width:0}
#project-icons{border:0;padding:0;margin:var(--xs) 0 0}
.project-icon-heading{justify-content:space-between}
#project-more{font-size:var(--note);color:var(--muted);height:var(--rw-control-small);gap:var(--xs)}
#project-more svg{width:14px;height:14px}
#project-more[aria-expanded=true] svg{transform:rotate(180deg)}
#project-icon-groups{display:grid;grid-template-columns:repeat(5,minmax(0,1fr));gap:var(--xs);padding:var(--xs);background:var(--soft);border-radius:var(--row)}
#project-icon-groups button{padding:0;height:28px;color:var(--muted);border-radius:var(--row)}
#project-icon-groups button[aria-pressed=true]{color:var(--ink);background:var(--paper);font-weight:var(--rw-weight-selected)}
#project-grid{display:grid;grid-template-columns:repeat(8,minmax(0,1fr));gap:var(--sm)}
#project-icons label{position:relative;display:grid;place-items:center;min-width:0;aspect-ratio:1;border-radius:var(--row);color:var(--muted);background:var(--soft);cursor:pointer}
#project-dialog #project-grid .session-symbol{width:18px;height:18px}
#project-icons input{position:absolute;width:1px;height:1px;opacity:0}
#project-icons label:hover{background:var(--over)}
#project-icons label:has(:checked){background:var(--ink);color:var(--paper)}
#project-icons label:has(:focus-visible){outline:2px solid var(--rw-color-focus)}
.project-upload-row{margin-top:var(--xs);color:var(--muted);font-size:var(--note)}
#project-upload{flex:none;border:var(--rule);border-radius:var(--row);height:var(--rw-control-normal);padding-inline:var(--md);color:var(--ink);gap:var(--xs)}
#project-photo[aria-pressed=true]{box-shadow:inset 0 0 0 1px var(--ink)}
#project-dialog #project-photo canvas{width:28px;height:28px}
#project-message:empty{display:none}
@media(max-width:390px){
  #project-grid{grid-template-columns:repeat(4,minmax(0,1fr));gap:var(--xs)}
  #project-icons label{aspect-ratio:auto;height:var(--rw-control-normal)}
}
.project-path-bar,#project-form footer{display:flex;align-items:center;gap:var(--sm)}
#project-path{flex:1}
.project-path-bar button,#project-form footer button{height:var(--rw-control-normal);border:var(--rule);padding-inline:var(--md)}
#project-up{width:var(--rw-control-normal);padding-inline:0}
#project-choices{height:clamp(85px,25dvh,184px);overflow:auto;overscroll-behavior-y:auto;border:var(--rule);border-radius:var(--field);padding:var(--xs)}
#project-choices button{width:100%;height:var(--rw-control-normal);justify-content:flex-start;min-width:0;padding-inline:var(--sm);border-radius:var(--row)}
#project-choices button svg:last-child{margin-left:auto;width:12px}
#project-choices svg{color:var(--muted)}
#project-dialog .session-symbol,.project-tree .session-symbol{width:var(--rw-control-icon);height:var(--rw-control-icon);flex:none}
#project-choices p,#project-message{color:var(--muted);font-size:var(--note);line-height:var(--rw-leading-ui);overflow-wrap:anywhere}
#project-choices p{padding:var(--md)}
#project-form footer{justify-content:flex-end;margin-top:clamp(0px,100dvh - 540px,var(--sm))}
#project-form footer button{padding-inline:var(--lg)}
#project-save:enabled{background:var(--ink);color:var(--paper)}
.project-tree{font-size:var(--ui);color:var(--muted)}
.project-leaf{display:flex;align-items:center;gap:var(--sm);padding-right:var(--sm);min-height:var(--rw-chat-nav-height);line-height:var(--rw-leading-ui)}
.project-row small{margin-left:auto;color:var(--quiet);font-size:var(--note)}
.project-row:has(.project-refresh)>button:first-child{padding-right:var(--rw-control-normal)}
.project-refresh{position:absolute;right:var(--xs);width:var(--rw-control-small);height:var(--rw-control-small);opacity:0;color:var(--muted)}
.project-refresh svg{width:14px;height:14px}
.project-row:is(:hover,:focus-within) .project-refresh{opacity:1}
.project-info,.project-more{margin-left:calc(var(--lg) + var(--indent));font-size:var(--note);line-height:var(--rw-leading-ui);color:var(--quiet);padding:var(--xs);overflow-wrap:anywhere}
.project-more{color:var(--ink)}
@media(hover:none){.project-refresh{opacity:1}}

/* One directory for the phone home and switcher. Keep actions out of the
   label hit area, and limit indentation so a deep name is still readable. */
#directory-tabs{
  display:flex;flex:none;gap:var(--xs);padding:3px;margin:var(--sm) 0;
  border-radius:14px;background:var(--soft)
}
#directory-tabs button{flex:1;min-height:44px;border-radius:11px;font-size:15px;color:var(--muted)}
#directory-tabs [aria-pressed=true]{background:var(--paper);box-shadow:0 1px 3px #0001;color:var(--ink);font-weight:var(--rw-weight-selected)}
#directory-tabs .dm-count{margin:0}
#phone-picker .sheet-head:has(#directory-tabs) #picker-title{position:absolute;clip-path:inset(50%);width:1px;height:1px;overflow:hidden}
#phone-picker #directory-tabs{grid-column:2;justify-self:center;width:min(100%,242px)}
#phone-session.dm-unread::after{content:"";width:6px;height:6px;border-radius:50%;background:var(--ink);flex:none}
.handset .dm-current #caption{display:none}
.handset #session-list{--icon-inset:20px;container-type:inline-size}
.handset #session-list .node-label{min-height:48px;font-size:15px}
.handset .host-fold{height:var(--touch);gap:var(--sm)}
.handset #session-list :is(.tree-toggle,.session-item,.group-empty,.project-children){
  --indent:min(calc(var(--level,0) * 16px),max(28px,100cqi - 224px),32cqi)
}
.handset #session-list :is(.tree-toggle,.session-item){min-height:48px;font-size:15px;gap:var(--sm)}
.handset #session-list .session-item,.handset .project-leaf{padding-left:calc(var(--icon-inset) + var(--indent))}
.handset #session-list .tree-toggle{padding-left:var(--indent);flex:1;min-width:0}
.handset .tree-toggle .session-symbol{margin-right:0}
.handset .tree-toggle .tree-arrow{margin-right:calc(-1 * var(--xs))}
.handset .group-head:hover:not(.has-current){background:none}
.handset #session-list :is(.group-more,.project-refresh){
  position:static;transform:none;flex:none;width:var(--touch);height:var(--touch);
  opacity:1;pointer-events:auto;color:var(--muted)
}
.handset .project-row:has(.project-refresh)>button:first-child{padding-right:var(--sm)}
.handset .project-leaf{min-height:40px;overflow-wrap:anywhere}
.handset .project-leaf .pick-name{white-space:normal}
.handset .project-more{min-height:var(--touch);font-size:var(--ui)}
.handset #home-directory :is(.group-more,.project-refresh){margin-right:-9px}
.handset #home-directory .session-symbol{width:26px;height:26px;border-radius:7px}
.handset #home-directory svg.session-symbol{padding:4px}
.handset #home-directory .project-leaf svg.session-symbol{padding:3px;background:none}
.phone-pins{display:flex;gap:var(--sm);overflow-x:auto;scrollbar-width:none;padding-inline:var(--sm)}
.phone-pins button{flex:none;max-width:80%;min-height:44px;color:var(--ink);padding-inline:var(--sm);gap:var(--xs)}
.phone-pins svg{color:var(--quiet)}
.handset #group-form{overflow:auto;padding:var(--lg) var(--xs) var(--xs);overscroll-behavior:contain}
.handset #group-form>*{flex:none}
.handset #group-destinations{max-height:calc(var(--phone-height) * .47)}
.handset #group-form :is(button,.destination),.handset #group-name{min-height:var(--touch);font-size:15px}
.handset #project-form{padding-top:var(--lg)}
.handset #project-host{overflow:hidden;white-space:nowrap;text-overflow:ellipsis}
.handset #project-body{padding-block:var(--sm);scrollbar-gutter:auto}
.handset #project-form input:not([type=radio]),.handset #group-form #group-name{font-size:16px;min-height:var(--touch)}
.handset #project-form button{min-height:var(--touch);font-size:14px}
.handset #project-up{width:var(--touch)}
.handset #project-grid{grid-template-columns:repeat(4,minmax(0,1fr));gap:var(--xs)}
.handset #project-grid label{height:var(--touch);aspect-ratio:auto}
.handset #project-choices{height:clamp(112px,calc(var(--phone-height) * .3),240px)}
.handset.short-view #project-form{padding-top:var(--sm)}
.handset.short-view #project-host{display:none}

/* Reply previews keep their natural ratio. The viewer also allows 1:1 scrolling. */
.reply-md :is(.reply-download,.reply-picture){max-width:100%;border:var(--rule);color:var(--ink);background:var(--paper);vertical-align:middle}
.reply-md .reply-download{padding:var(--sm) var(--md);min-height:40px}
.reply-download bdi,.picture-viewer bdi{min-width:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.reply-download small{font-size:var(--note);color:var(--muted)}
.reply-md .reply-picture{display:flex;width:fit-content;min-height:40px;min-width:min(70px,100%);white-space:normal;overflow:hidden;cursor:zoom-in;margin-block:var(--sm)}
.reply-picture img{max-width:100%;max-height:min(400px,52dvh);object-fit:contain}
/* Let the picture set the dialog size. A narrow portrait still has room for the tools. */
.picture-viewer[open]{
  --pad:var(--md);--head:64px;--picture-ratio:1.5;
  --limit-x:min(840px,78vw);--limit-y:min(800px,78dvh);
  --fit:min(var(--picture-width,100vw),calc(var(--limit-x) - 2 * var(--pad)),
    calc((var(--limit-y) - var(--head) - var(--pad)) * var(--picture-ratio)));
  display:flex;flex-direction:column;margin:auto;padding:0 var(--pad) var(--pad);
  width:min(var(--limit-x),max(404px,calc(var(--fit) + 2 * var(--pad))));
  height:min(var(--limit-y),max(240px,calc(var(--fit) / var(--picture-ratio) + var(--head) + var(--pad))));
  max-width:none;max-height:none;overflow:hidden;outline:none;border-radius:18px;background:var(--paper);
  box-shadow:0 18px 64px rgb(0 0 0 / .16),0 3px 12px rgb(0 0 0 / .07)
}
.picture-viewer::backdrop{background:rgb(15 15 15 / .34);-webkit-backdrop-filter:blur(3px);backdrop-filter:blur(3px)}
.picture-viewer header{display:flex;align-items:center;gap:var(--sm);flex:0 0 var(--head);padding-left:var(--sm)}
.picture-info{display:grid;gap:1px;min-width:0;flex:1;container-type:inline-size}
.picture-info bdi{font-size:var(--rw-type-body);font-weight:var(--rw-font-strong);line-height:var(--rw-leading-ui)}
.picture-details{font-size:var(--note);line-height:var(--rw-leading-note);color:var(--quiet);font-variant-numeric:tabular-nums;white-space:pre;overflow:hidden;text-overflow:ellipsis}
@container (max-width:128px){.picture-details span{display:none}}
.picture-viewer header button{height:34px;flex:none;border-radius:var(--field);padding-inline:var(--md)}
.picture-viewer header .picture-zoom{color:var(--muted);padding-inline:var(--sm)}
.picture-viewer header .picture-save{color:var(--paper);background:var(--ink);gap:6px}
.picture-viewer header .picture-save:not(:disabled):hover{background-color:var(--rw-color-action-hover);color:var(--paper)}
.picture-viewer header button:disabled{opacity:.48}
.picture-viewer header .picture-close{width:34px;padding:0;border-radius:50%;color:var(--muted)}
.picture-viewer .picture-close svg:not(.art){width:19px;height:19px}
.picture-stage{position:relative;flex:1;display:flex;min-height:0;overflow:auto;overscroll-behavior:contain;scrollbar-width:thin;
  background:var(--rail);border-radius:10px;color:var(--muted);outline:1px solid rgb(0 0 0 / .07);outline-offset:-1px}
.picture-stage img{display:block;flex:none;margin:auto;max-width:100%;max-height:100%;object-fit:contain;cursor:zoom-in}
.picture-stage.actual img{max-width:none;max-height:none;cursor:zoom-out}
.picture-stage img.picture-placeholder{width:100%;height:100%;cursor:progress}
.picture-loading{position:absolute;inset:0;margin:auto;width:36px;height:36px;border-radius:50%;display:grid;place-items:center;background:var(--paper);box-shadow:var(--elevation)}
.picture-stage p{margin:auto;padding:var(--lg);text-align:center;font-size:var(--ui)}
@media(max-width:720px){
  .picture-viewer[open]{
    --pad:var(--sm);--head:60px;
    --limit-x:calc(100vw - 2 * max(14px,env(safe-area-inset-left),env(safe-area-inset-right)));
    --limit-y:min(80dvh,calc(100dvh - 2 * max(14px,env(safe-area-inset-top),env(safe-area-inset-bottom))));
    border-radius:16px
  }
}
@media(max-height:480px){
  .picture-viewer[open]{--head:52px;--pad:var(--sm);--limit-y:min(80dvh,calc(100dvh - 2 * max(14px,env(safe-area-inset-top),env(safe-area-inset-bottom))))}
}
@media(max-width:520px){
  .picture-viewer header{gap:var(--xs)}
  .picture-viewer header button,.picture-viewer header .picture-close{height:44px;min-width:44px}
  .picture-viewer header .picture-save{padding-inline:10px;border-block:4px solid transparent;background-clip:padding-box;border-radius:12px}
  .picture-save svg,.picture-zoom span{display:none}
  .picture-viewer header .picture-zoom{padding-inline:var(--xs);font-variant-numeric:tabular-nums}
  .picture-zoom::after{content:attr(data-short)}
  .picture-viewer header button:focus-visible{outline-offset:-2px}
}

/* Preview replaces the main pane on wide screens. The phone presents it
   over the existing project list so a return preserves the exact location. */
button.project-leaf{width:100%;justify-content:flex-start;text-align:left;min-width:0;border-radius:var(--row);font-weight:var(--rw-weight-ui);color:var(--muted)}
button.project-leaf[aria-current=page]{color:var(--ink);background:var(--selected);font-weight:var(--rw-weight-selected)}
.viewing-file .session-item[aria-current=true]:not(:hover){background:none;color:var(--muted);font-weight:var(--rw-weight-ui)}
#file-viewer[open]{display:flex;flex-direction:column;position:absolute;inset:0;z-index:4;overflow:hidden;width:100%;height:100%;max-width:none;max-height:none;margin:0;padding:0;border-radius:inherit;box-shadow:none;background:var(--paper)}
.file-head,.file-label,.file-modes,#file-icon{display:flex;align-items:center}
.file-head svg{height:16px;width:16px}
.file-label{min-width:0;flex:1;gap:var(--xs)}
#file-name,#file-location{white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#file-name{min-width:0;outline:0}
#file-location{flex:none;max-width:48%;font-size:var(--ui);color:var(--quiet)}
#file-icon{flex:none;gap:var(--xs)}
#file-icon::before{content:"/";font-size:var(--ui);color:var(--rw-color-soft-icon)}
.file-head>button{flex:none;width:var(--rw-control-small);height:var(--rw-control-small);color:var(--muted)}
.file-head #file-back{display:none}
.file-modes{border-radius:var(--field);background:var(--soft);padding:2px}
.file-modes button{color:var(--muted);padding:2px var(--md);border-radius:var(--row)}
.file-modes button[aria-pressed=true]{background:var(--paper);color:var(--ink);box-shadow:0 1px 3px #0002}
.file-message button{min-height:28px;padding:0 var(--sm);color:var(--ink);border:var(--rule);font-size:var(--note)}
#file-body{overflow:auto;flex:1;min-height:0;overscroll-behavior:contain;scrollbar-width:thin;scrollbar-color:var(--edge) transparent;outline-offset:-2px}
#file-body:focus{outline:0}
#file-body:focus-visible{outline:2px solid var(--edge)}
.file-markdown{padding:var(--xxl) var(--xl) 64px;width:min(100%,820px);margin:0 auto;line-height:1.75}
.file-markdown h1:first-child{font-size:24px;line-height:1.34;margin-bottom:var(--lg)}
.file-markdown h2{margin-top:var(--xxl)}
.file-source{margin:0;display:flex;min-height:100%;min-width:100%;width:max-content;tab-size:4;white-space:pre;color:#24292f}
.file-source,.file-source code{font:13px/21px var(--rw-font-mono);font-variant-ligatures:none}
.file-source code,.file-lines{padding:var(--lg)}
.file-source code{display:block;min-width:0;white-space:pre}
.file-lines{position:sticky;left:0;min-width:50px;text-align:right;color:var(--quiet);background:var(--paper);border-right:var(--rule);padding-inline:var(--md);user-select:none;-webkit-user-select:none}
.file-message,.file-image{display:flex;gap:var(--md);padding:var(--xl);align-items:center;justify-content:center;height:100%;flex-direction:column}
.file-message{text-align:center;color:var(--muted);font-size:var(--ui)}
.file-image{background:var(--soft)}
.file-image img{max-width:100%;max-height:100%;object-fit:contain}
#file-body :is(.hljs-comment,.hljs-quote){color:#687582}
#file-body :is(.hljs-keyword,.hljs-selector-tag,.hljs-meta,.hljs-doctag,.hljs-operator){color:#ad2850}
#file-body :is(.hljs-title,.hljs-section,.hljs-built_in,.hljs-type,.hljs-selector-class){color:#6840a5}
#file-body :is(.hljs-string,.hljs-regexp,.hljs-addition,.hljs-template-variable,.hljs-link){color:#126343}
#file-body :is(.hljs-literal,.hljs-name,.hljs-symbol,.hljs-number,.hljs-attr,.hljs-attribute,.hljs-bullet){color:#0956a3}
#file-body :is(.hljs-variable,.hljs-property,.hljs-deletion,.hljs-selector-id){color:#904208}
#file-body .hljs-emphasis{font-style:italic}
#file-body .hljs-strong{font-weight:600}
.handset #file-viewer[open]{position:fixed;inset:var(--phone-top) 0 auto;height:var(--phone-height);padding:env(safe-area-inset-top) env(safe-area-inset-right) env(safe-area-inset-bottom) env(safe-area-inset-left);border-radius:0}
.handset:has(#file-viewer[open]) :is(#phone-picker #session-list,#home-directory #session-list){overflow:hidden}
.handset #file-back{display:flex}
.handset :is(#file-location,#file-icon,#file-close){display:none}
.handset .file-head>button{width:var(--touch);height:var(--touch)}
.handset .file-modes button{padding:6px var(--sm)}
.handset .file-markdown{padding:var(--xl) var(--lg) 56px;font-size:15px}
.handset .file-lines{padding-inline:var(--sm);min-width:36px}
.handset .file-source code{padding-inline:var(--md)}
.handset .file-image{padding:var(--sm)}
@container status (width < 500px){
  #file-location,#file-icon{display:none}
  #file-name{font-size:var(--rw-type-body)}
  .file-modes button{padding-inline:var(--sm)}
}

/* Desktop owner workspace. Mounted below the session overview. */
.shared-launch{flex:none;justify-content:flex-start;height:var(--rw-chat-nav-height);padding:0 var(--sm);margin:0 var(--rw-chat-nav-inset) var(--sm);color:var(--muted);border-radius:var(--row)}
.shared-launch span:last-child{margin-left:auto;font-size:var(--note);font-variant-numeric:tabular-nums}
.shared-launch:is(:hover,:focus-visible){color:var(--ink);background:var(--over)}
#shared-files{width:min(712px,calc(100% - 2 * var(--lg)));padding:0;max-height:calc(100dvh - 2 * var(--lg));font-size:var(--ui);color:var(--text)}
#shared-files[open]{display:flex;flex-direction:column}
#shared-files :is(header,footer,.shared-tools,.shared-item,.shared-tools label){display:flex;align-items:center;gap:var(--sm)}
#shared-files header{padding:var(--xl) var(--lg) 0 var(--xl)}
#shared-title{margin-right:auto}
#shared-files .icon-button{display:inline-flex;align-items:center;justify-content:center;color:var(--muted);border-radius:var(--row)}
#shared-files .icon-button:is(:hover,:focus-visible){background:var(--over);color:var(--ink)}
#shared-add{height:var(--rw-control-normal);padding:0 var(--md);background:var(--rw-color-action);color:var(--rw-color-inverse)}
#shared-add:enabled:hover{background:var(--rw-color-action-hover)}
#shared-add:disabled{opacity:.5}
.shared-guide{padding:var(--sm) var(--xl) var(--lg);color:var(--muted);line-height:1.6}
.shared-tools{padding:0 var(--xl) var(--md);border-bottom:var(--rule)}
.shared-tools label{min-width:0;flex:1;max-width:320px;border:var(--rule);border-radius:var(--field);color:var(--muted);height:var(--rw-control-normal);padding:0 var(--md)}
.shared-tools label:focus-within{border-color:var(--rw-color-focus)}
#shared-search{min-width:0;flex:1;outline:none;color:var(--ink)}
#shared-count{margin-left:auto;color:var(--muted);white-space:nowrap;font-size:var(--note)}
#shared-list{min-height:min(230px,32dvh);max-height:50dvh;overflow:auto;overscroll-behavior:contain;padding:0 var(--xl);scrollbar-width:thin}
.shared-empty{min-height:min(230px,32dvh);display:flex;flex-direction:column;align-items:center;justify-content:center;gap:var(--sm);color:var(--quiet);font-size:var(--note);text-align:center}
#shared-files .shared-empty svg{width:40px;height:40px;color:var(--muted)}
.shared-empty strong{font-size:var(--ui)}
.shared-item{padding:var(--md) 0}
.shared-item+.shared-item{border-top:var(--rule)}
#shared-files .shared-icon{width:24px;height:24px;margin-right:var(--xs);color:var(--muted)}
.shared-info{min-width:0;flex:1;display:flex;flex-direction:column;gap:2px}
.shared-info b{overflow:hidden;text-overflow:ellipsis;white-space:nowrap;text-align:left}
.shared-info span{color:var(--muted);font-size:var(--note);font-variant-numeric:tabular-nums;overflow-wrap:anywhere}
.shared-item button,#shared-cancel{height:var(--rw-control-small);padding-inline:var(--sm);border-radius:var(--row)}
.shared-copy{background:var(--soft);color:var(--ink)}
#shared-files .shared-copy:hover{background:var(--over)}
.shared-delete{color:var(--muted)}
#shared-files .shared-delete:enabled:hover,#shared-feedback.error{color:var(--rw-color-error)}
#shared-files footer{justify-content:space-between;flex-wrap:wrap;padding:var(--md) var(--xl);border-top:var(--rule);color:var(--muted);font-size:var(--note);background:var(--soft)}
#shared-feedback:not(:empty){padding:var(--md) var(--xl);background:var(--soft);overflow-wrap:anywhere;font-size:var(--note)}
#shared-manual{margin:var(--sm) var(--xl);font-family:var(--rw-font-mono)}
#shared-transfer{display:grid;grid-template-columns:1fr auto auto;align-items:center;gap:var(--xs) var(--md);padding:var(--md) var(--xl);font-size:var(--note)}
#shared-transfer span{white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
#shared-transfer progress{grid-column:1/-1;width:100%;height:6px;accent-color:var(--ink)}
.shared-drop{pointer-events:none;position:absolute;inset:var(--sm);display:grid;place-items:center;background:var(--rail);border:2px dashed var(--edge);border-radius:var(--field);font-weight:var(--rw-weight-group)}
@media (max-width:540px){
  #shared-files{--xl:12px;--lg:8px}
  #shared-files .shared-item{flex-wrap:wrap;justify-content:flex-end}
  .shared-info{min-width:calc(100% - 48px)}
  .shared-guide{font-size:var(--note)}
}
@media (max-height:480px){
  #shared-files[open]{display:block}
}

/* Persistent session history. Match the surrounding chat and phone sheets. */
#show-journal{flex:none;gap:4px;height:var(--rw-control-small);padding-inline:6px;border-radius:var(--row);font-size:var(--note)}
#show-journal svg{width:16px;height:16px}
@media(max-width:920px){#show-journal span{display:none}}
#journal-dialog[open]{display:flex;flex-direction:column;width:min(720px,95vw);height:min(76dvh,840px);overflow:hidden;
  padding:0 var(--lg);background:var(--paper);color:var(--ink);border:var(--rule);border-radius:var(--lg);box-shadow:var(--elevation)}
#journal-dialog::backdrop{background:color-mix(in srgb,var(--ink) 28%,transparent)}
#journal-dialog header{display:flex;align-items:center;gap:var(--sm);padding-block:var(--sm);flex:none}
#journal-dialog header{border-bottom:var(--rule)}
#journal-title{font-size:var(--rw-type-title);flex:none}
#journal-session{white-space:nowrap;text-overflow:ellipsis;overflow:hidden;color:var(--muted);font-size:var(--ui)}
#journal-close{margin-left:auto;flex:none;width:36px;height:36px;border-radius:50%}
#journal-views{display:flex;gap:var(--xs);padding-block:var(--sm);flex:none}
#journal-views button{min-height:36px;padding:6px var(--md);border-radius:var(--row);color:var(--muted);font-size:var(--ui)}
#journal-views button:hover{background:var(--over)}
#journal-views button[aria-selected=true]{background:var(--rail);color:var(--ink);font-weight:var(--rw-weight-selected)}
#journal-pane{position:relative;container:history-pane / inline-size;display:flex;flex-direction:column;flex:1;min-height:0}
#call-queue.with-history{display:flex;flex-direction:column;height:clamp(226px,42dvh,400px)}
.with-history #hide-calls{flex:none}
.with-history #journal-views{padding:0 var(--md) var(--xs);border-bottom:var(--rule)}
.with-history #journal-views button{white-space:nowrap;min-height:32px;padding:5px var(--sm)}
.with-history #journal-pane{padding-inline:var(--md)}
.with-history #journal-rows{scrollbar-width:thin;outline-offset:-3px}
.with-history #queue-rows{flex:1;min-height:0;max-height:none}
.with-history #queue-rows:has(>.call-empty:only-child){display:grid;place-items:center}
.with-history #call-count{display:inline-block;min-width:1.4em;text-align:center;background:var(--over);color:var(--ink);
  margin-left:var(--xs);border-radius:var(--row);font-size:var(--note);font-variant-numeric:tabular-nums}
@media(max-height:540px){
  #call-queue.with-history{height:min(51dvh,252px)}
}
#journal-rows{flex:1;min-height:0;overflow:auto;overflow-anchor:none;overscroll-behavior:contain;
  padding-block:var(--xs);outline-offset:-3px;scrollbar-width:thin;scrollbar-color:var(--edge) transparent}
#journal-rows time,.trace-duration,.trace-index{color:var(--muted);font-size:var(--note);font-variant-numeric:tabular-nums;white-space:nowrap}
#journal-rows .journal-message{display:flex;flex-direction:column;align-items:flex-start;gap:var(--xs);padding:var(--sm) var(--xs);
  line-height:1.55;font-size:var(--ui);overflow-wrap:anywhere;white-space:pre-wrap}
#journal-rows .journal-message:is([data-kind=request],[data-kind=resume]){align-items:flex-end}
.journal-message:is([data-kind=request],[data-kind=resume]) span{background:var(--rail);padding:var(--sm) var(--md);border-radius:var(--row)}
.journal-message[data-kind=note] span{color:var(--muted)}
.journal-message:is([data-state=failed],[data-state=gap]) span{color:var(--rw-color-error);font-weight:var(--rw-weight-selected)}
#journal-status,#journal-latest{position:absolute;left:50%;transform:translateX(-50%);color:var(--muted);
  background:var(--paper);font-size:var(--note);white-space:nowrap}
#journal-status{top:var(--xs);padding:var(--xs) var(--sm);border-radius:var(--row);pointer-events:none}
#journal-status.empty{top:50%;transform:translate(-50%,-50%)}
#journal-latest{bottom:var(--sm);min-height:32px;display:flex;align-items:center;gap:var(--xs);color:var(--ink);
  border:var(--rule);border-radius:20px;box-shadow:var(--elevation);padding:4px var(--md)}
#journal-latest svg{width:15px;height:15px}
#journal-rows summary{list-style:none;display:flex;align-items:center;gap:var(--sm);min-width:0;
  line-height:1.45;font-size:var(--ui);border-radius:var(--row);padding:6px var(--sm);min-height:34px;outline-offset:-2px}
#journal-rows summary::-webkit-details-marker{display:none}
#journal-rows .trace-call>summary{font-size:var(--note);color:var(--muted);background:var(--rail);
  padding-block:var(--xs);min-height:29px;margin-block:var(--xs);white-space:nowrap}
#journal-rows .trace-call>summary code{min-width:0;overflow:hidden;text-overflow:ellipsis;font-size:inherit}
#journal-rows .trace-call>summary time{margin-left:auto}
#journal-rows .trace-arrow{width:13px;height:13px;color:var(--quiet)}
#journal-rows details[open]>summary>.trace-arrow{transform:rotate(90deg)}
#journal-rows .trace-icon{width:16px;height:16px;color:var(--quiet);flex:none}
.trace-name{overflow:hidden;white-space:nowrap;text-overflow:ellipsis;min-width:0;color:var(--text)}
.trace-total,.trace-state{display:inline-flex;align-items:center;gap:var(--xs);flex:none;font-size:var(--note);white-space:nowrap}
.trace-total{font-variant-numeric:tabular-nums;padding:1px 6px;color:var(--muted);background:var(--rail);border-radius:var(--row)}
#journal-rows .trace-state svg{width:13px;height:13px}
#journal-rows :is(.trace-step,.trace-batch)>summary{position:relative}
#journal-rows :is(.trace-step,.trace-batch):not(:last-child)>summary::after{
  position:absolute;content:"";left:calc(var(--sm) + 7.5px);height:12px;bottom:-6px;background:var(--line);width:1px}
#journal-rows :is(.trace-step,.trace-batch)[open]>summary::after{display:none}
#journal-rows summary>:is(time,.trace-duration){margin-left:auto}
#journal-rows summary>.trace-duration+time{margin-left:var(--md)}
#journal-rows .trace-batch>summary .trace-name{font-weight:var(--rw-weight-selected)}
#journal-rows summary:is([data-state=failed],[data-state=stopped]) .trace-name,
#journal-rows summary[data-state=failed] .trace-state{font-weight:var(--rw-weight-selected)}
#journal-rows summary[data-state=failed] :is(.trace-state,.trace-icon){color:var(--rw-color-error)}
#journal-rows summary[data-state=failed]{background:var(--rw-color-error-bg)}
#journal-rows summary[data-state=running] .trace-icon{color:var(--rw-color-active)}
#journal-rows summary[data-state=stopped] .trace-state{color:var(--muted)}
.trace-log,.trace-children{margin:0 var(--xs) var(--xs) calc(var(--sm) + 7px);border-left:var(--rule);padding-left:var(--sm)}
.trace-log{padding:var(--sm) var(--md);font-size:var(--note);line-height:1.65;background:var(--rail);border-radius:0 var(--row) var(--row) 0}
.trace-meta{color:var(--muted);margin-bottom:var(--xs)}
.trace-raw{display:flex;align-items:baseline;gap:var(--sm);padding-block:2px}
.trace-original{min-width:0;overflow-wrap:anywhere;white-space:pre-wrap}
@media(hover:hover){
  #journal-rows summary:hover,#journal-latest:hover{background:var(--over)}
  #journal-rows summary:hover .trace-icon{color:var(--ink)}
}
@media(max-width:530px){
  #journal-dialog[open]{padding-inline:var(--md);height:88dvh}
}
@container history-pane (max-width:430px){
  #journal-rows summary{padding-inline:var(--xs);gap:var(--xs)}
  #journal-rows :is(.trace-step,.trace-batch):not(:last-child)>summary::after{left:calc(var(--xs) + 7.5px)}
  #journal-rows summary>.trace-duration+time{margin-left:var(--xs)}
  .trace-log,.trace-children{margin-left:calc(var(--xs) + 7px);padding-inline:var(--xs) 0}
  .trace-raw{flex-wrap:wrap;gap:0 var(--sm)}
  .trace-original{width:100%}
}
.handset #journal-rows summary{min-height:40px}
.handset #journal-latest{min-height:40px;bottom:var(--md)}'
]

{ #category : 'node sessions' }
RwHomePage class >> html [
    | page |
    page := self layout copyReplaceAll:'@CHAT@' with:self chatLayout.
    page := page copyReplaceAll:'@SECURE@' with:('https://',RwMcpServer browserAuthority,'/').
    page := page copyReplaceAll:'@DOWNLOAD@' with:RwAgentExecutable path.
    page := page copyReplaceAll:'@FILE@' with:RwAgentExecutable fileName.
    page := page copyReplaceAll:'@SHA256@' with:RwAgentExecutable digest.
    page := page copyReplaceAll:'@VERSION@' with:RwAgentExecutable version.
    ^ String streamContents:[:s |
        s nextPutAll:'<!doctype html><html lang="zh-CN"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover,interactive-widget=resizes-content">';
          nextPutAll:'<meta name="theme-color" content="#FFFFFF"><meta name="mobile-web-app-capable" content="yes"><meta name="apple-mobile-web-app-capable" content="yes"><meta name="apple-mobile-web-app-title" content="Rewire">';
          nextPutAll:'<link rel="manifest" href="/manifest.webmanifest"><link rel="apple-touch-icon" sizes="180x180" href="/rewire-180.png"><link rel="icon" type="image/png" sizes="192x192" href="/rewire-192.png">';
          nextPutAll:'<title>Rewire · 对话</title><style>';nextPutAll:self styles;lf;nextPutAll:self chatStyles;
          nextPutAll:'</style></head><body>';nextPutAll:self icons;nextPutAll:page;
          nextPutAll:'<script>';nextPutAll:self script;lf;nextPutAll:self chatScript;nextPutAll:'</script></body></html>' ]
]

{ #category : 'rendering' }
RwHomePage class >> icons [
    ^ '<svg width="0" height="0" style="position:absolute" aria-hidden="true"><defs>
<symbol id="mark" viewBox="0 0 128 128"><image width="128" height="128" href="data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAYAAADDPmHLAAAAAXNSR0IArs4c6QAAIABJREFUeF7tfQecFEX2/6uq7pnZODO7K3ERBBQlI1FAAQMGTIh6ovc33OnpKaLnKT8VT1GUO8zh1NMzneeZMaFwBgQVEBBEgoCC5CjszszGmemuqv+96u4Jm2eYRUCGD5/Z3a6urq73rfdevVQEDn1+1TNAftVvf+jl4RAAfuUgOASAQwD4lc/Ar/z1D3GAQwD4dc1Ahw7DPWXMdayUsr2U0IYCgCR8OyGwqfSnz+f/umYDfj1KoK/DyMuAkusIYf0JRbI7H2n9ICWAFCCFuVACfyq4YfbLvwYwHPQiwNdp5LlE0seBau0opSCR0GAT3aJ8DSxY1wU3NxMirw2s/+yjgxkIBy0A/B1PHiqJ9jChWn9CqLXCAYAQAlKKOjiABQYESAwoyBGkuVCAOS60fs7igxEIByUA/B1P+7uk9DrGdHvF2yy+JttP5AAKH4mcIfF3CcKIvqKBMWHPpq92HExAOOgA4Os48ndUcz9PCAMheHw123IeVzhygTixHR3AIrjFISwxEP/Z5g7crAYh7w1smjXlYAHBQQUAf8eTvUBdG4BofovIyPlFAku3iK0ILLkNAiQ0KoXxqagpJmJ9CEtEEDA3CiFuDG6c/f6BDoSDCgC+TqeNp8z9GBJQCGGv9PjKRo4A3NgihXhO4/Dcni2fbserhcUntuUaXEkIu5Iwrbg2USVI4egGcf1B8MhswmB84Kc5Kw9UIBxUAPB3PP1jYK6R9uKPKX1IeCLNtQLELcF1Hze4an3tTxwNlE6lTDvS4grILeLkxb4dcFlAMwAEf8Y02MTybbNKDjQgHFwA6HzGKkJdxziavEMoySMbs6q1btu3T69qKoF87UfcRDX9LiA0HwFQWywgR3D0BUBUBASP3h3c/OVjTX3G/tDu4AJAp9NXUM3d3ZlYR4mT3FjrqaK9UwEA9pHb+fjDdEO/Dxi7CpVKXP2OEplkT4hxCAmcR1czCTeUbv7i0/2BwI2N4eACQOfT36XMfW5ce3cUQQlEiB8FGDcH1s2c3tik1Lzu6zC8NwB5jDL9BBQLFgisVorbEKp2HImKJ0g+nQJMKNk4Z02qz9uX7Q8qABR2Ov160NyPI5GSt3A20UCt0PeDP804N51J9h4+/HzK2MOEsnYxTmArh44RKd4v7hg4cGGMK9s098l0nrcv7jmoAFDQ+fR8QrWNuA10Jg93fM7KtLRC3AiE7w3+NOMv6UwwOpOCICcQot1KKMtSOqJM3HHg8+KKosSdh4geH9g8b246z2vuew4qAOBkFXQ8/XdEcz0PhNpcwGbTlIJwjECSgwm8Y+iH6RvSneCidkPacKI/TBj7DT4r0YTsACLGJbixMrDpix7pPqs57zvoAICT5e94xpOEadcSqsVFQcwwZO3nhVH9aOm6j/60t5ObXzx0INO0J4FofZHTJK5+R0fAv3FpnBra8OUne/u8TN+/XwDA3/3SnhS0TiDMtgAkD0DsAEm2mpq5JLTi1UA6L+3vNOoPhJBxhOo9CGNxn4AtB6SIrin98YNj0um7rnsK2p/wewH0Psq0lo4hKu59xG1i+LHSjXNvzNTzMtXPLwYAX4+rhjEh/wxMO4kQmo2y2tpXowcOzbcShMlBgrleCvM1U7BHyte8nLKhxd951DyqZQ12lEKHOFKY4cDa97MyNZHYD4oFg2o/MaZ5nH6d5wpuvBvc9OV5mXxeJvra5wAo7PGHowHoPwh1D7PM77Z/PkZ4tK6hEwfjM9DsajllBA+HgRv3lax+/d5UXtx/5FmzKXMPT7wH++NmtCqw9v2cVPpqrC0CwKTaKkI1b/LzAIQZnhbcPO/8xvrY19f3GQAKul/bDgiZTJjrMsv5ImwfvUNkJLjloCFEWiCI+e6tfbfgSqPeDsK8vWTNm/9qaLJ8nUcPI0Q+RDW9r2pXw9MreeS70rUf9MnUhPsOH3KZJGwqpVrLuK3AsRkggKN/DW3+6vZMPS9T/ewTABT2GHeupBoaaVTYlSK+tX+K/wwCTSx2sIYDDovwuJ+2iGhdR4BIMxKQkr/EiHx69+ppa/Gyv+MFXqkbVxAJf6BUP8bSzp0tWtyhgyZiwSOPBNdNv2lvJ9J7+FDccn5Kqd4XBxvfDVg9WyKHY6jZyaHNX83a2+dl+v5mB8BhXf/UWeiwnDBPlkV0m/gKBBahFUGRyPY1/BnB4IgHZ/XHrG8CdQScbK4m13LtWs1j8X4JAR5xl7DtyRO4DTT2ahvoEMJ7+JC3KXONSbQ3xH0RdkyBMJcFN33RO9PEy0R/zQ4Af48b3md67tkWa7dXcyIIbC4gZRQkN4EQByCONQ/B4DAAkSAW4gaXGH+PxfvZfv+YSzgeDma5hKP3lq79IC1DUOKkew8/7iRCXZ+hn8BiUAnhZPbq59wEKsXQwOav5qVDsLw2fYsI0y4knPwY2r7gs3T6aOieZgXAYb3HHynA8yOyfisOz1H47GAMiawxXMXNyOsMxLMlq15ciIMtPu6CrIqQdhEFejVl2kAAFbxtxewp06uzW7AVRMcObwMgZqu3uYDjyVM7DNN4L7Du/dGZmEhv+yEzKXWdVjfbtzgckXxcIA1TcJs2fbOrqD4BKJ1ACcuyOd17wa0LMzJ25/2bFQCFPW8aT/ScuHs0tkI5SCNcJmV0ssdtPrV9ybP1umn9x/ymOyV0ChDtLEpxP2+xcWVc4Y4DxonUseWAIw9svQG/BI+sA2k+G1j74QOZID724Wt/vERjU2wylQ5gjUEK8wvBxf1lW+fNSPV5+e2OG0uB3E8oBqfEtVcEmpDmX8q2LEhpJ/SLcQBfj5se0t35N1muU+cjQfIIcFl1bHDZE0ubOjn+oy4YSqj2DNP0rsJW7Jx+HTetE/kbnzSBYqUEpHlr6Y/vP9fUZzWlne+Iwe2J1Deiolnzw83IS2Vb5l/RlH6SRcrAvkTSxwjVhsRD1JK3L8I0Noa2LTgi1b7ra9+8HKDXn6cSLX9CPESLqveSPArCJD0DKyavSPVFCrucf46k5CYAdgKlGq61BGzFRYwUfAVI46XsKvfTW7e+VZ3qcxprX9B2YLHQPVusLa0TMGKPhUeeDWyef3VjfTjXczr0b6VzhlzuCqe/5Hvj7yi4sTO0dUHrpvbdWLtmBUBRr1v+ILXcZ5yXkhIVOwQBA8l5mZTGPaVL73qosUHWdz3/qPP66xQGSYBCxXilrBYA37iYtmj3qrcq0u23qff52h9fRaiWZE1E45XiSKbxoUnJrRWb531fX39FRUPyuMe8ThLtL4Sy7IafG0tY+b/Q1gX3N3WMjbVrVgB4u9/SSXNlrwOixyNv1YqxQKAMJjz6ExH8pj1Lb/+gscHub9e97YbMoJrr9Ni4bFEXjxoSANycD0T8M1eSN7Zu/VpxovziQQMppddIKS+kVG+E8HbvuOWV/I7QlgX3ZXIemhUAONDCXrd+QPT8s1SQhlLikO5IfPxvAwGVGx75lIAcX7Lk5v06giZJZrcffCIh+ixib1TjOQdWq3gcoWX0QgOU2sHYASs218LfYt0mB7KoFqjHzDKpGF+xeeGqTBJfjTHTHdbsD7mA7s5ZBxQ5JYoABlJt62xRgGJBadJMGYKEGX5cgvvOwJKrQ809tkz072133DTK3PU6eWIKqrOQY7YCZzdD1Na2TsILcwOA+FNwy8Jmyz9odgBYXOCO84jmmqZAoAI1UHmzQYCEVxwBAaHZ+kG0BKQxqWTR1X/PBJGas4/84uMKCCGfUqYfW/d6iiejOO5hy25g5S7E/hbLO1BW0ar/6RKTQlu/ztiWtb452CcAwIcX9Jw4CKh+B9GyRxHqUUBQqz72bYsFBIEtHqQIryJSjNuz8LLZGSPi5Rs8eXr4WJNCe8pEG8EEABPbgYpN1Q/3Sas+QHHxcVnlFO4GYP+PUq1VfKy2faJmMEoNC6Vqb4eWgTRfNKP01opd83/O2Ds30NE+A4AzhqJj7+krQH+SankDwWH9jk5gf6NIkNLhDBK4Uf2BJHBDcMHYjelOSt6lGy4DRq8DT1Z/6dJBahIJD1L95yCIAQBhELxyoYDoU3zKwLTqA+QXH3cnodptlDKPY4+oy0Rs5SxYb6OMW4LP4YJfXb5t0Y/pvmM696UNAF/rY04QkvTkHN6u3L1qZ6oP9/f520VUy3qI0Jw2SUCIgcHmBDGxYIKQ4Smuipwpu5afWtnU5/ku3H6udGuPgzuvndRljOCK+Bq3flffHCS1AUFNgGhos4DwtfyuISnXB0D7PWP6rRLoGEpZh7qMRTh+IYwqIuRsLvl95dsWfd3Ud8pku7QAkN+y+yuE0ktUtK3lon1IN4279+z5oTyVwbXpOyk7TL23EpLzF6LhbsjSASzRgP8RBPbfbCCACO8QwrijdO4ZLzT0LN95G0eA5ppK3EX9QddAUjNOcCQ2Et0hvGZxAfxdUI67VkB/IVATSCQ4zxTVE+COk9ISD6gjMKCDBOF9CKG6veQ3EykWB7YuXJ7KfDVH25QBkN+y+3jK2GM1FR4h+C4i5cTQrpXPpzpQX5+/t6cafYBovgsIddsgSCA8MMC5U4ojhgoRCtysDEgqXxKa9nTZp8OseICTF3ul23MFcbn/IF0Fx1BXrn0PswmcsNqR+LppsX8dCW8CKA7BbdGAYgHBQEAaVSCqA4/D7SffkOq77e/tUwdAqx4rKWXd6noxO+16uRDy2vKfv0/Z/env+8xQqmc9RVh+D6AumxM4QEAQaCAdSyLaFHBHofbVAgTVAI1yUssGqmeBxO0mTbiHERCJKx+Jjyve/paa9TtoUnEBBALRpOIEVCMgjDDIqsBlcOspaekGmQBCUfdx/SSVjJry+92rnsqIpTNlAHhbd/+REMycbeiDhh3jDU3Tbi7dtnxrqi9fNOiVq4BmTwEtrwhFQCLhgTIQQIEwDfBnJDTVXMCRS2g6EKar6/g3YYMF22K8ERLXYv0GcFoJkoYVFxBuAPBoIHXkELZSSJETWIoi/lNVZqpCJeDmHeC6ERmZ/KbMS1Hvm4dzwe8kQEdYwS64reQYEbWWSPlyVr7noa1fP5K2ryNlAOS36nYtpdqTTbEhKe1WiodoxD05EFiSkmHH3/dN7/9W4CTi8t9I0EyOOoG96p1vylyKsEh0UIQnivAICmyDhOcyASyAimTpFgHVzwndeK7qhaNVfYCsP33X1tAjV0IWuxKys4uli1rKoa0PIIeRBI01AmRgzziYMLLZU706dJjkKfNWTiREv0OBPRZKp+Y0AQhVS4kpRu1Z/WxapWtSBgBOmK9115sAtIfq024TkW2JBblFAh9TtvP7b5qC+sQ2RQPeOUq43A9T3TsKmNte3bYhSRFZB4HWRE232D6xVz/+zeYSCiS84gcJ5v8F32jboFWN3f3VaKlr94M3r7NSDIkAwuzCUqh+lJfOlDeefEaq75FK+6Led14iAP5GNb3YIbwKm1NBs07oXDykTppVP2m0qteu5f9u8u7IGU9aAMCbvS16dAQiHySMjW6YG8SzaaVpPhD6eeWEVCbDaesfMnMo0VzPEJe3K+oHKtlDKYUOZ8BvWywoEYDAwL1WVYkQ0VtD73RsejzAAx/nANNWgdd/uNqrJ85SZWiFHDeiZzrv0Ng9Lfrc08sEeJIy9xAlclSkk6pdaEUXISeSph0DGQeA8heYlf8pWfncbxt7Rs3raQPA6cjbovspQMkThNIuNYFgGUCSs3IEN6aX7Vp5dqoDddoXjvj0HEH0m4iWcwJuHSXRFBfAla9WP+oI0kQv4woK5kvZ7tynt77VLjUZ+fLHObSKLoMcfyd8J2Hb6nEMsiy4DMadlNEAz5Y9H2hhUP43orsup5QRrDpC1Yq3Ce+AQAW/IgCsv8fFAv5ogDSqjytd/dKCVOZ2rwHgPCy/ZfcbCCX3EMLy414xq/tERwf+hXPz3rJdK/Y6KLPwpHn9OYFBQGkh2tQ5YdUA+jeuXLZo91vd01LU3C99eLbJ3A+TLG8naaKjBn11GNdvh5eHSt4S1516YSqTXG/bvs/oflL1J5TzjOl5zup2Vn189VtR0kJEgUDUAkCsyFW8ZhGPVk0JrHphYipjyxgA8KF5bY8upFy7Fwi9BgM/8H9iOFg8XJpjJc6h6WwVU3m5VNq6pr99NIl4HhVu76lSoCUIM1FobJ4RCCrYI1Rynbju9KdS6buutoX9/nGOJPAw07I6KsIr2c5BSnv120RWSTLcAJARALNquhBVayglt6gdgZ3t7MRJch5+L7DyhZSCRjMKAOdFfW279pacvU+odrhim7HafHboNKPAubG6bMeKrns7kXt7f9/Fn3o3V1fcXQHZN0iRDSLMQBoEpEltfQutnchxCciK8t0iYBwBtzTdFF1zfIV9XzxaavIJyrJOtjxAKOdV4ogCAcEtnrDC4/Ebw+XBqJwlaXh86dKHVDxAQbfLv2N6dq/44rI8jtysnhP4/l8jUpmTZgGAUhIP7+GXEXiSUjY2KWPGLseq4gTNyCVlu1a9msqAM9n2qLnTx7UuKJhU6XEVri6rAFHNQFRREBEGgOyfW/8VnSIRIJUVl/OrT28wJa2+8eUf92YBk/xuSl1/JBQ1WEeW48q3iI9yHBU962cTQFT+BLz65pLv7n0vsd+Cbpd+QzVPv5oxBMKsnl/6/b+HpDJHzQaABN3gQ8r0USoYNMaynIwZ8Wlox7KRqQw4E22zpr/ZVniyPtAPyzq2p9cPWYzB2soK2FNpgqhiIMIUZJSC0gFQ74oYQCrLHjevGpWWKbjouPdullS7jVBXQUyJU0R3ZLn97QCBV1UJs3JyYOkdf6tTfHT77beEZcXyGp155Ub1nMDqV/YPDuAMvKCgc77pyvqBsrifPKYbSAG6Ec3bvXtVWgpbWmCYPj3b45ariM/bnjAJLXN06JidA9Wcw7KykMUFqhlIBEFEggxVLCdR81HjqlEvpvq8FoNndBKUvAMsu6fFRpxVb38navUqNS4MIlr+AmN84u5vJtTrYS3oevFGpme1t0RAfA0LM/xR6ar/nJnKOJudA+BgfG26TwLiuitxYPE8fXlm2c7vUna5pvKSiW09M965BLz5rxAdA1UJgG5A1/x88Go6bA1Xw5aKMIhKCqIkvFOWRSYYl57973Se5T/+vxMoy56qsqIUO3dYfSLxDUveSwOEWTaf8uj4Pd/esKSh5xV1OTtPsNwytILWcsiZ1c+Xrn79ylTGu28A0LZbLyn176ydQXIZV2lGbw/tWvnXVAa9N22zPnznAlLgfVMwrPuH8YgS/DkMjsrJA1MIWPbzLjD3VE+p4vp9cNZZTS4smTgm/4hPn6LM+0eChior2MMitNq7J3IBA6RZvk2YFTcHFv/x9aa8l7/LmGuYnv20FUKHdyRwAKPq5tI1b6YUZr9PAAAdOni8UW+1k0TpvKgq1MAjj5XtWLnvSqfMftHjMYs2E2/+YWr6kAtoHDp5dPBXR6ftrq7+8+ohozY1hRh1tSk4cc4VoOW+gHGPBGMlOCp20uIACVxA8gqQRtndHh6+f/uSq5sMNH+XMWs0V04XZP9WVRXcauNWS6Cd4LjS1W/8MoagxibM26ZXkBCWVDnDdh8/F9qx/KrG7s/kdf2DacdqWa4vICc7VylQ1VXLPMwcFxhx3l6VcvOe9FVHxjwrqZaTpez2uMVzQOBwAl4NxAy+KUzj5tJvxm5J5b0Kjjz3EeLKvtFKRY9nJFn5FZF1JavfaMRLW/tpGeMARUVd8qLM3ZVQxkM7ltY6XcPbulcJoawgcfWrZEdu/Kts54rLU5kI1fbxGcXgJh2AiJ/hD6NSjqPLmz69iGvRMVyQ9ZFR52WkrGvBKfP/S1yFp+JqVJY7THdHto8GJDTVRoMBMKsuKPl6dMqFIvxHnjuBMH0qRbO3mgArfd4xUxOz+o97fpj2j1Tnca8AoFKYQdwqAS4CIEda2r1lmpRSfCYkubdi59Iv8Pe6OIBqx40XQztX/K5JA39kZgdK2T3SrZ1FXLoPmDLSApiRUhDRGVyDW+CKUSnHJzbp2Y00Khg5fzBovnlUQ6XP8tgpEJgGUBBghnd9xqLRy0u+PmtbKs8r6nzmcJOQqUzzDFCHYKittH2+gR1VKni0JKcC2qWTA5k2ALKL+rbWXXImENbLiXG36uTFlTys4CE5f4IQmUWIdmUsDDZhBiQ3HgztXH5Lo5Py0CcnEbd7GuTkeImGChCGc0vLI02QJ0ogkfLt0gjfyK84861G+8twA/9pS/5B3YVXW7mB6MjBYhYIcBNEeNe3OdWuoVu/Htxkp5Svw7k+wszbCdNuUXEPMcJbufEIAlz9+N7CjF4a/PGdtHYraQFAsXs9ewXTXPZeVK3lJJOvpWA5p3NY12t+lA4gjAtDO1c0TLCHZg0Gl2ceycHAENR8JOAeHqN4KSOx3xUgiAnUCM4VJDrOOO+8ZRmmc73d+UZ9v4268tsoACgGjaZcAYSXgxkp7xSadfz6po6l8MgzBgpJpzHd09YKH7dWPM6g8naidxLRhU8xwq8F1r57cVP7rtkuLQB42/R5jVD9orhzJzHGPflkDWWuVI75ugDAQY9W5zcYTTx1bh5xwXKZk9tBrXLMICPciiTXLCBYWWZSxfARXQDxCKBaNXjMsmc75hZMXNJvxJ50J6gp9xWc9V03yXwrCcYp2NXM8Ft5Pqt3/Cv43wFN1nF8HU97iGnum2zWZq0iZ6tnF6BwQCBldElOpXZ8Oqw/pos15QUT2+S16T2EApuLiZ6WrLdLr9Y8oKnO8/gSe0I2aTwT2rHimgbH8NdP7yXewyYShrV+MU7PIjaGbFGXTXRFfASEAOpGAHCg2Ry65OeAN2qGdgYD96wJZz8OI0ag/bVJn5yP3u1tUqM6cvqFPzR2g/fMFb/RPIe9rjhyPFQeKBHAq3aPDs7sk2TLr68/b8eRH2la1hkO0WOFpxIIbxUgwe1l9GOmu87f2zT4lDmAt03vqYS6JtSd7eKc0hVPfFQsLF7mKfbuUhiLXaY5ojEzML1/7nLI8fVQMXloV0GlD7N6NAHEZQJ1ExW4SfB3XQLN4uq/P5fBkdm5EBUCvi8PQWR31RqorDojfPaFDRaIzp457VqB+QQ52RhTDrKycocUxlWR08bUa630nfn9eJrdUoXKx8rSKUdfFYqjY0qm92w049nb6dR7GXVPtOR7fNUrEKhgUJtUggcl8HtLf/wgJYNPfaBLGQC+Nr2nU81zZqKf3yIy6gDmAxLgGErZmUll02IRNZaeAJJ/4jKNMY0RX+kR9y+QNBtPbbGrjCEEMF4/GthCXNX/otn0HOLL7UHcBIhbxADQPT8fcjUNNlVXwbaKMABnIMvKd3jKja7B0aODdU0IOolkVvZWkp+X7MIOBHeHTz2nRX2T6Dt7zR0kq+Xk+IER9iESRgVwGiwse6tbaUNcxHfEyBOIpn+BxqMYa06KRUMyqYCQZxlld+/54QMVzJqJTxoA6DOXMNeQWq5IbiwObf+2Pw7Kp0y/2iMSyAg8TcNKfFRO9ZVSwLNlu5Y90aTBT1qQT7O1EHFbFV2T4gqCuyaLu4bfiX9n/5p+PsvXH6SF2e1pjoA2uS5on5UN5YYB31eUW+5d/HABIlh6TeT0Mc/U9fyc/75zGs/3ziSaRYgYlwtHQIZCncJnnl+nIuc7b+0k4mmtfB1JE8orgYndeY1FJ/k7nrqWaO7O8THFI6kUVzGjG6WUZwfWz0i5pE5j85wyAPxt+y6QhA2sueUTprEwtOPbQUkP7NDBk2fk9WGcuTllK8u3L0lNGZs026d7/AGhe5IOfVAm5MDPd4p7hk5OfJ7nw3cmsiL3xF4tW2W5KIX1VZXKxYvRPBYAOMhA8PfhM86rM60s65O3x9KigldRgCVV+jYMgGBZ/6qR59d5fKzvvA2TSLYFgKSPWQka53m732pRr7fT1+GUy4nmejFWGyh25Jmddsejr0jhuT648b06uVZjBG7seloAAIq1+2p8hLkwsG1JMgAae3pj1yfMzdPz88vAnR0rohBbmZU/3x29Z8ikml0c8+V/Wxfl6PeXZ3t+uzYSBRGNV/GSZeWhMKsqhhEX1kmQbvM+vMjV8rDXkku+SpBRA8yyYP+VA0fVDYDzt04m2a3uSByLKmMXLYM8szK7oaDUgo4jZwFznZjEOxwDjxl5L7j+45RCvBqb0prXUwaAt3XfBVTTFQASFUGLA2QYAKjYT1omqTsvxlytyuECoKLkCeOv/cfX98IFs6cNqjb0x2RO9gAlrqqqq8GIjgyfXr+9f+g3s8a6inyvYsh54odHomCUB/vPO3ZknQDwXrT1KZLV6o/WPbbKi2LPKIPgf/z1zrE66ZRowcRagw4QpDB2EEKOLl03syxVoqbSPmUAWCJAUyIg8dNcANDvWLaLeHwt1NOkc/gTBVG+Z7bxQJ8TG3tZz8x3h0sJ3RkV06pOG9Ng9kzLOe+OJUUFr6IJL8ltbRhglgb67xlRtwjIu2zTV9TdciiOT30wKQU1nmhwe9nLLdrWN0Zf55PPoeB6z9H8E8PPhRn+S3DDZxkrCFnfGNICAFCLA9RAwMLAtsWZFQEA4P6/pbMhu2g4USXm0KhkT3C4EmQ40j78ePfNjYGgqdezPnp7LCkselXa4I6BwDSBhIL9q0bVBoDnDz8drpGsTVTLtwAqcA1TwPGKqt2fl/+73Un1AuCIk+9gmmeyU/jSaWcVy450L103u94Sc019p8baZQQASjuXvFkA4Lnp2ymQ2/I2tarUyrKidTFKl4T2PFL5D0xTy8zH9fa7Y8FXoERA0o4jGgVZXt7fOP+cWiIg55rvHyNZrcaD1ICgsolcAMeJP1fsmlz2cke1U6nr42t/4hNU94xTTCMxclqYEFj/Scq0SWcWUn6Iv22/BcgBakekog6QeQ7g+vPyo6mWv5piAQmVDYWTa8XrUyRMVcWplS8cmZHDmFz/+fAi6fW/hhzA2QWo94xwWB6XAAAUvklEQVRGAULl/Y1Lk5VA9/glpzG9YCawPDUmRXQcn6RYCxlIuPTo8heOrteSWHDESS9JigdoxM85tKKloyWBDZ8WpUPQVO9JHQDFFgDi7Mo50sVYGGoGEYDPyb5x1cfgPmwkBSQ8ASqw0igG1VKg1VUVEKk6pew/R6QUCVPXRLEXPhpLCgpejVvj7JVpmgDBUH/j93EAaP+3aDAjuZ9R3Z8FHIlPgXC0eVirX1aWfFT5TOcGAzR9R4x4hWlZlyRVC1ORPnxXcP2nCcWmrNF62w3pJyVh7oj2/e7dczISSJs6AJADsGQdwBIBYmFg66KM6wD44rnXrhwh3IWfY3UxnFycaIJFpAyq4vdp1MTiDW+5iDl+91tHpB0PwP454zfE738dRUAsFQzZsxEFWhEcaFx51iKYNLeNxtnjRPOOoTTXIroDAGH/bBrAK8qODz/bpcEII1+HES9RzXOZIwJiJeO4URLY8JniAN72J5xIpLiDUDbC2p5aVkEp+FpC5Mu5nD/kVCBNdfVj+5QB4G07YIFVwz9ZbgFHO0DzAACflXPNmjeJu9UFFL1BppW2RbmmsngoTjxm0YRLt4NRPjH43lEvpTMZ2vMzRsoc38eAaeXqBe2dB5cgdwdmk3LPPADPldTjb0U4U8SnQouNRwETxVP57ler/97tksbGUNBx+CNAPTc64tQ6CwH9/AYeb/pPCSJMCLs+vk204gBjH3XQlrk0CjCqatNX+6Y+QCIAEl9QcHNhqBkB4P3jcj/n3mVUL2yHq18aoCafmCgOTCubFnPozAjIaMlnnMux5dO7pGZ5fGZ6EcvO3w2u7IQjjSyZzsMSSNQF1LAIzqSuEkcU0W3CIyihMrglXF7VA57t12hBDH+HE8cS5nq1bre6FVfguNEtkCDBrVlPrEAqubFRr2Y90hELKXMAf/GABfVaAptJBDhAy/792j5M5nxJtYJcXGmoA6gTZuywa4qKgXOGULQswKNl14Rm9H6zsZWYeJ09+8lXMs8/FLdz6MdQ+RqYIYRcx6DAhEsBwFr9yI2Q+9jyvzJULqNiSPSRnk2y2fs6DPcRqgesaOnkMxWcwpGWWHAygBM5QHJ8heTRfwc3z700lXdNSwT8kgBQouCSLT0oYTOZflhbipyAW0kXRBHfScDAnzFWsApktPTawMx+Tzd5Yp6acS7N9r4LGp5wZm3phIHHz1sr31rxFvuPEd4ETB3bDtwYGZ06IKW9u7f9sGc13XNVfGXbLmXbtRyXRfZPsVNXEt/IOoyLm3xQ2da56tidpn7S5AC1DUGC4y6g+XSAxBfKGbu+pWa676Mu7+9VJAgGo2BcPI+iMqr+Y0QuigVhVGDRxxMCHw/8qqmTQp+Y8QTkFY1TtYbU1g7zBCVQqam0cdyJMIn6B25FDYDKyucNKSfClEG7mvoMpx2eeC6M6jlM9/SxPKb2ylbBJY4XNS4KktrUiLISwrgvtGlukk+isfGkDABLB6jLEmg02y6gvpfIu2DjcQzoA4TmDcG5wAgcjMJFAKhce84xcBhEpHQrdVV13fPB0KYXsnzs47toVu4koSq+4monluwHDQSCwRRI+C9omN9q3Dd0r7agRV2G5JkRfRpl+imxZI8aYXQqwFaa06XgawjRrPoANT5CRN4LbZqfkvMoZQCgCKjTF5AmB8jtNLKFy4x0klSrDGyYlVblzIJz1/5eAnuOaLlKFFj5dlZKlrLN4t66eudjpbOOTy0D6eH/ngzAbgfqGkE0j1UtxBTAosZq0xR3wx3D3mhshaVy3XfEsOuJJFdJQnso/cM5OleKz0Ga40vt00d87YZ+RzS9Vy0A8Ojs0OZ5jfpHEu9LAwADa9kBVIfCWBjYsrBJdoC8NsOLNJ3cKQlcSCmzj1pVbK5cgjmHcnJb6ebU7OD+c5b3kAa8wjz+nsrvL0xVkF4lZyArNSogWl3VouKrE3anQpRY2/s/O16VKTXFSrj95JQPsU7lmbmtjj9M87BuVMpI6aYvatUQ9rUbsogwXQXfJGkC3JgX3DJvaCrPShkAvnYD5xKqx4oQxPewxqLgloW1nUQ1RuM/4qSeUvCPqOYudi5ZfVhWCQyM4Nwok5JPDm34/MFUXuawMxa1Mk22mHl8bTE5A/+r2HxcSagkhffcGJwzIn6MXSqd70dtfYcP+ZZQvda5x4JH5oS2fN289QG8xQNnUKbHz8mxJ0YKc21wy4KjGpon3xEnticAyyjTvZbzI15DSP2slBp796siyIzvODUvKPtpzrqmzr/3lC9PYiz/MwzRVmXW7B7VwYtGaFbp7GEnN7Wv/bWdr3jwxv9FEbWvrQNEZ4Q2zx+VyrjT4ACDXiRUrxXnjpOdzSM527cvqf8QyA4j5gHRBmNSg7Pq4373munOjm9dVgsR/Utww6wmR8H6hs9ZxNwF/a0CS3akssBTQysgO6xlp5Khk8pk7ou2LVv2zAm78yrwyLzaIiD6fHDL181bH8BbPGAC0zxTrYyVRPzgZEevDG1dVGe1cN/hJ1xGmeulWKJD7NaEJEdbs01Ke1amb0x95o8G13/yp6ZMcuGwj2+TesEUHB9NCNUWZhi4UdE7OPe0fZYx1JTxptLG227QNZS5nk6Munbul9y4ObhlfpMXCt6XMgfwtx5wvNT1L2sfcIihWtGVoa0LetT1QgXth70jqT46Dho7dcZujIkmGBETy3fHwSkrmC0W0AwqIr8NrJ/1n8YmrHDo9NHEXfiO0toTjmvBylsiXHpq6fyzMuI+bmwczXHdWzzoB6q5EkStIzIFUJMPLt02P6WDJ1IGAL6Ut3jQesr0I6xECMsdbH0w1898MLDl61rJnt72w1czph+dGEeo7gVRIQR/hFB2IiqXWP41BgLVrdM3Rtugac84JrD+swajgAqOe28wdflR3CRkLtmlVs3AmJJ557zTHMRp7j7ziwc+ypjrhhiHTDxXWPD1wc3zOqU6hrQA4CsedD1Q/fGk0GmbWNb5N8afg1sWPJw4GF/7YT9TpquqHIkKoBCR10KbvlLJjQVHnDhSEvY6obrfcn3aqVaJZVB49KPg+o8b9LMXDJk2iND8r61Ty+1sehVMaoI0Qr8pXTA6Jf9AfZOa17bXUZqEFpTChpKty1JK+06VUN7iAbcQot1vpeTVIBv+yqPXBrYsaLrJ2+G8qQ4E26MiEnXnbZZACyhLYNMx4uL+21hIgd4S2DJPmWD9HYYFgWjeRL1Bxfeb4ReDm76K1Qco6DSynRDmi1TLOsniMDYIYlxGAOfRfqGfPqm3mFLRgLf7gSvnG6BWIai4viKBR0rGBhZe1KR6PHXNTVG7Pm2iJn+AADmNEFpgpW5hFA8PAhHv/89dPSm487u0D7eq+Uxf8aDhEuRUxvQByC+TU/IsIAhhluRJ2S6duIC0OAA+1Ndu0OWE6S9alSrQh52oFDpySVninpAAWZS6rkzKcXOEBo8+GNj0ZZLIaNPmrOwqd3ge1TxWUeaEkCmrHEr074GfZl5fH3i9A17rp7vyvrEyRi0AWeOTwKOBsYGFl6QFgLyWPa+klEymTG/liD6rVk/CwY+SB4kko4M7v5uTzuJy7unQYbgnaFbdClS7y9kux7+To5a5Gb20bNvCfVcfwBmk7/BBbwNxjUnOEkqwUSdmuVikSKoRoVYPNy8s3fxFrfoA+R1POZJR/UdVEsVWBGNGJ25sDfw0o119E1zY/8X+xOVdhKc/OcSxQMBBGIGLA4sufy0V4uS06N5S0+irhGgJZtb4akRw4ccK5rD8+JzIweXblqakkDljym/T7yJK2QOEasVqxdtBqo7oTBy7MMOvh7Z9MzaV90lsmzYHcERBxJ37NRCth8Xaa8qmuAJnPdThDNbJmWiu1SpJXn2BDN6Op/6HaZ6LY5ZCJxACLXycd9mzfkadtYEQAKDnLIof0mXvLgQHHgldHFj8uyYDIL9lz4sIJU8m1jeq/S7JBi2L2/D1WqS6dyonqfna9OsDhDxBmWuIVRHEnq+EVLUkA5o0l2Rz44SGbC+NAWOvAICdF3QemC8j9C1JtZFJZeCSbASJj4kZeEDI6NOhTXOvrW+QBZ1PP59Q11vxxAmnWgZG/0QuKF038+065fSAf/QDLf8biecIJW0DAXikdGxTa/Llt+x+PWXa43WdjFJzNVocJpFoKlT+7uD272qlr9Ucc27Lni00zf03QrUr4iwyWd5b1UEcUasqQ3+sRbLOTycKKGMcILEjb7vjbiaETaRM9ymWXQ8AYgjmxmK9mo5o6AUKOp/ajVDPylqnbavQ6fD1gZ9m1nm2cGH/J/sDy1uUnHJlndBJjNDFexZf1ygHyG3VYxijdE7N2oaOTpEoluJlXFS4ZiykXHDj27Idy/o2tAq9bfpNIIzeRayDkWo0tX5XHNC5InlQcn5PcNuiRxpb3U25vtccIPEhBW0HFnPG7qJUvzKRaMkvJhG9n2jVbExj6M076qwiXZLdqAckKplK8RLRWwPrPppaJwfo80Q/6cr+pqYIUDqAGRobWHxDg0qgqoGkudZQprVx2H3NPAicOJMbyxnA+5Kw3wFlbZO2xcqAySG0fWmdc+xr0+8cIORhQrWOcbrHm1rafuJpK6qk3rM6dd29Z8u8X64+QFNQ5S8+vqdg/HECbJjl5LFSnUHylUSSpwJbvmrSftV7+Cg/dbNSBAB+kpNRq28PrJtRZ4nZwv6P9icsexHuApIJh+cQl10cWPynBjlAfqvuj1Omq11G/P4E4iCQpLy8fOdyVTre27r3FMK025K3aJYJO6iXZsHGjWFn3gpa9ekqGHmMEP3k2mZxa5qSTexovzBmMU7Gl+5cqM4LyOQnoxyg1sA6DPfkGdE+TKduHtVWlm+fk1KULpZKY24SiFsH40Yd06y6M7j2o6T6AM7zC3s/2J+4LQAkERFdwrzi4sDim+sFQGFxr7aGKbcyhieT1SxsRYALvkxKuKRi57JY7J+3de+JVHPdm2R0squmCFJdWLZ1VSkeIUtF5B6g2nWJ27l4AShn9HGSCGGuJwL+HNy+qEk1htIBRvMCIJ0RJdyjKmNLVmadJh6XrYobmJG7S9d9UKeCVdj7r/1Bz03SAZxtIDHKLt6z9LZ6AeBr1f3PQHUVhxBb/fYscWFulVI7tmLn0qSgkvxWva+lmv5kTTFhAYJPo5Kuk4RchTuJurZyViBE/MWllFVSGpNDW5fUeV7AXk5r0u37NQBwpAVHjZbqMMhEky66dnn4icDa6XXWByjsd+8AQnMWOhwg7q9AS2D5JYHvJtZ7Som3VY8vCNVOqDXJ1iGYw4M7V6jKp4mf/OKeA6l0LXAU30T/SNyzmbBDqMXmFdzUSWBS8BdNM3prxa7lP2eS0PX1dSAAYBdhrloFmoQZnhNY+36d0S+Fve/pT3QUAcmFHlBH50b5xYGld9XJAZSvnZKK2p5OZdqeX7ZrZb3HsfjaHrtdAm2dvO20jGIICIbpZlg9NNHD6VBF6UdyoRDmdaEd3zZ4XkCmQbHfA8B/5OjZVHMPt8LFLJOuKpTIoyCjpH1g/Vu1PIOFvf/SH7ScRYlVtyxCYLh4xcWBpffUCQBv6x59CWGLHUUs0Y/AhTGhfOfKB+ojQF6r3rcwTbs/yXuZYCJGADhm40QQSMm3CWHeXLZ9aVrm6b0FxH4PAG/ns6fo7pzbYlWx0e+A+3kVOxh+JLhmWq36AIW9Jg4gOoqAeDFLtTJV8gSKgCl1ioD8Vj3OIIR95MjypNUsxDnBXcs/aGjC89v0fp9S7WxM4EzW5OM7mPj9KMbMe7KBTt0bS95BD4DCo8YcLZm2GkOgHMJbqxnzAFQU0qmla95OCvAo7DVhANFyYwBIUK8sHWDF1DoB4G3V/UIg7A1HBCTqDoJHB5XtWtVo1k1+m94vEqJd7pyO4uguMR1flZKNvslAv7l0+zcpnRewt8Su6/79ngPgoP1dRn/M9JyRFgu1TKLWB82lvEIK85TEkzIsAGTVDQDFAR6smwO07DaWMf1VtMPHUrUVGwcAwzg2uHvV0qYQIb91b8wMvuF/3KS/imqyPaVSim+JkDcF7RL6TemrudscEAAo6nLeCEFdn+N20HE6WQYmGwTq8GTzLUa08btXvbSzoPtNg6kre14tJRAPqDArLyhd/lCdPoT8lt3GUqbHwBHzPlpHt/cP7VhZZ5Ww+ohUUDAwX7iifTil3B2tWJaKY6i5CR/jSPvqQXv7HH+XMW8wPftCJ0gEl6Uylar9OipYBJ1L20HA84RknUBc3mFYWTpea9eyzEmz8qSS5Y9+Xtd48lv3uIQAfaW2SVfg/mFA2c7vv9nb99jf7j8gOABOmrfHxX4W5cuo7mmHbFUFkCrNGq9SO4AUtwpYThztBgwsZxC+or0dEwYYUaOwbNUjddbuzW/d9RJKXK/UMumqOr3mIQD80uhtcdRvepkanUuZO9eynjlVtC1/gyUW0AWsKSAobTwWQ4c5/tWflyx/tN6ybfktul7CdNcr6iSOJD8AKp2HAPBL0189399lbE9CYQbVs9riylZKIdrtVe0cTC7BvyHhcfUjQPBvGHzCgYjwOXuW/73erRwCgDA9SQQ4JmQpD4mA/QIAOIgW3ce2jHJ5n6Zl/x5z+FEHsOISkf6493cIb3MIdWxf5NHSFU80mFhiiQD9lcTIJUvpPCQC9hviJw6k4OjfDgbG/kao+3i14tXqx22izRGs81swiHRiycqnpzT2EsgBqGbpADUNOUIYh3SAxibwl7ru73r5xQDkDqq5jrF2BNZIJDdnCSonB1f8s5YDp85dgA0AdW+SLQCLMx0SAb8UfZv83LyjLy1066w754QHVr2Q8img+a16nE4InZFoArbi8DgAl51CP69o8slfTR70L9zwgNkG7ot5Kirq0sbQXNucA7EcTkBA7A7uWFHvkTH7YmzN9YxDAKgxs94W3f8IlNwPhOTaOwD0y/+ubOfKfXbEfXMRu65+DwGgntn2Hda1N9e16vLtyxs9Nm5fEizTzzoEgEzP6AHW3yEAHGAEy/RwDwEg0zN6gPV3CAAHGMEyPdxDAMj0jB5g/R0CwAFGsEwP9xAAMj2jB1h/hwBwgBEs08P9/w7mEQcxEYtnAAAAAElFTkSuQmCC"/></symbol>
</defs></svg>'
]

{ #category : 'node sessions' }
RwHomePage class >> layout [
    ^ '@CHAT@
<div id="rw-tip" role="tooltip" hidden></div>
<dialog id="install-help" aria-labelledby="install-title">
  <h2 id="install-title">添加到主屏幕</h2>
  <p id="install-note"></p>
  <p id="install-secure" hidden>先在手机上核对并信任 Rewire 的局域网证书，再用 <a href="@SECURE@" target="_blank" rel="noopener noreferrer">HTTPS 打开对话</a>。如有安全警告，请先核对证书。</p>
  <form method="dialog"><button autofocus>知道了</button></form>
</dialog>'
]

{ #category : 'web' }
RwHomePage class >> resource: item method: verb [
    | response |
    (#(GET HEAD) includes:verb) ifFalse:[
        response := ZnResponse statusCode:405.
        response headers at:'Allow' put:'GET, HEAD'; contentLength:0.
        ^ response].
    response := ZnResponse statusCode:200.
    verb = #GET ifTrue:[response entity:(ZnEntity bytes:item second)].
    response headers at:'Content-Type' put:item first; contentLength:item second size;
        at:'Cache-Control' put:'no-cache';
        at:'Cross-Origin-Resource-Policy' put:'same-origin';
        at:'X-Content-Type-Options' put:'nosniff';
        at:'Content-Security-Policy' put:'default-src ''none''; connect-src ''self''; script-src ''self'''.
    ^ response
]

{ #category : 'rendering' }
RwHomePage class >> responseFor: info [
    | response |
    response := ZnResponse ok:(ZnEntity html:self html).
    response headers at:'Cache-Control' put:'no-store';
        at:'X-Content-Type-Options' put:'nosniff';
        at:'Referrer-Policy' put:'no-referrer';
        at:'Content-Security-Policy' put:'default-src ''none''; connect-src ''self''; worker-src ''self''; manifest-src ''self''; style-src ''unsafe-inline''; script-src ''unsafe-inline''; img-src ''self'' data:; media-src blob:; base-uri ''none''; frame-ancestors ''none''; form-action ''none'''.
    ^ response
]

{ #category : 'node sessions' }
RwHomePage class >> script [
    ^ '// Wait for the chat script to select the layout. Even a tap can trigger focus-visible on phones.
document.addEventListener("DOMContentLoaded",()=>{
  if(document.documentElement.classList.contains("handset"))return;
  const tip=document.getElementById("rw-tip");
  let anchor,delay;
  function hide(event){
    // WebKit may report a scroll as the chat restores its position during a refresh.
    if(event?.type==="scroll"&&event.target.id==="history"&&anchor?.matches(".host-fold,.host-more"))return;
    clearTimeout(delay);
    tip.hidden=true;
    anchor=null;
  }
  function hint(event){
    if(event.pointerType==="touch")return;
    const target=event.target.closest("[data-tip]");
    if(!target||target===anchor||!target.dataset.tip)return;
    hide();
    anchor=target;
    delay=setTimeout(()=>{
      if(!target.isConnected||!target.getClientRects().length){hide();return}
      (target.closest("dialog[open]")||document.body).append(tip);
      tip.textContent=target.dataset.tip;
      tip.hidden=false;
      const box=target.getBoundingClientRect(),w=tip.offsetWidth,h=tip.offsetHeight;
      const above=box.top-h-6;
      tip.style.left=Math.max(6,Math.min(innerWidth-w-6,box.left+(box.width-w)/2))+"px";
      tip.style.top=(above<5?box.bottom+6:above)+"px";
    },420);
  }
  document.addEventListener("pointerover",hint);
  document.addEventListener("focusin",e=>{if(e.target.matches(":focus-visible"))hint(e)});
  document.addEventListener("pointerout",e=>{if(anchor&&!anchor.contains(e.relatedTarget))hide()});
  for(const type of ["focusout","pointerdown","keydown","scroll","close"])
    document.addEventListener(type,hide,true);
  window.addEventListener("resize",hide);
  window.addEventListener("hashchange",hide);
},{once:true});
(()=>{
  const button=document.getElementById("install"),help=document.getElementById("install-help");
  const standalone=matchMedia("(display-mode: standalone)");
  const ios=/iPad|iPhone|iPod/.test(navigator.userAgent)||(navigator.platform==="MacIntel"&&navigator.maxTouchPoints>1);
  const mobile=ios||navigator.userAgentData?.mobile||/Android|Mobile/i.test(navigator.userAgent);
  let installPrompt=null;
  const standaloneApp=()=>!!navigator.standalone||standalone.matches;
  const display=()=>{button.hidden=standaloneApp()||(!mobile&&!installPrompt)};
  if(window.isSecureContext&&"serviceWorker" in navigator)
    navigator.serviceWorker.register("/sw.js",{scope:"/",updateViaCache:"none"}).catch(()=>{});
  window.addEventListener("beforeinstallprompt",e=>{
    if(ios||standaloneApp()||typeof e.prompt!=="function")return;
    e.preventDefault();installPrompt=e;display();
  });
  window.addEventListener("appinstalled",()=>{installPrompt=null;button.hidden=true;if(help.open)help.close()});
  standalone.addEventListener("change",display);
  display();
  button.addEventListener("click",async()=>{
    if(!ios&&installPrompt){
      const pending=installPrompt;installPrompt=null;display();
      try{await pending.prompt();return}catch{}
    }
    document.getElementById("install-secure").hidden=window.isSecureContext;
    document.getElementById("install-note").textContent=ios
      ?"用 Safari 打开，点「分享」→「添加到主屏幕」，如有「作为网页 App 打开」请开启，然后点「添加」。"
      :mobile?"用 Chrome 打开，点右上角菜单，选择「添加到主屏幕」或「安装应用」，按提示确认。"
      :"请在浏览器地址栏或菜单中选择安装应用，按提示确认。";
    help.showModal();
  });
})();'
]

{ #category : 'rendering' }
RwHomePage class >> styles [
    ^ '/* Generated from rewire.tokens.json by sync.mjs. Edit the source only. */
:root {
  --rw-base-paper: #FFFFFF;
  --rw-base-fog: #F7F7F7;
  --rw-base-wash: #F2F2F2;
  --rw-base-hover: #EEEEEE;
  --rw-base-chosen: #E6E6E6;
  --rw-base-line: #E5E5E5;
  --rw-base-outline: #D2D2D2;
  --rw-base-quiet: #666666;
  --rw-base-muted: #555555;
  --rw-base-graphite: #343434;
  --rw-base-ink: #191919;
  --rw-color-canvas: var(--rw-base-paper);
  --rw-color-rail: var(--rw-base-fog);
  --rw-color-subtle: var(--rw-base-wash);
  --rw-color-hover: var(--rw-base-hover);
  --rw-color-selected: var(--rw-base-chosen);
  --rw-color-line: var(--rw-base-line);
  --rw-color-outline: var(--rw-base-outline);
  --rw-color-primary: var(--rw-base-ink);
  --rw-color-secondary: var(--rw-base-muted);
  --rw-color-quiet: var(--rw-base-quiet);
  --rw-color-action: var(--rw-base-ink);
  --rw-color-action-hover: var(--rw-base-graphite);
  --rw-color-inverse: var(--rw-base-paper);
  --rw-color-focus: var(--rw-base-graphite);
  --rw-color-error: var(--rw-base-ink);
  --rw-color-error-bg: var(--rw-base-wash);
  --rw-color-error-hover: var(--rw-base-graphite);
  --rw-color-soft-icon: #818181;
  --rw-color-tip: #292929;
  --rw-color-active: var(--rw-base-ink);
  --rw-color-active-bg: var(--rw-base-chosen);
  --rw-color-bolt: var(--rw-base-graphite);
  --rw-color-reading: #292929;
  --rw-color-selection: var(--rw-base-outline);
  --rw-space-xs: 4px;
  --rw-space-sm: 8px;
  --rw-space-md: 12px;
  --rw-space-lg: 16px;
  --rw-space-xl: 20px;
  --rw-space-xxl: 24px;
  --rw-space-block: 32px;
  --rw-space-section: 40px;
  --rw-radius-row: 6px;
  --rw-radius-field: 8px;
  --rw-radius-soft: 12px;
  --rw-radius-round: 999px;
  --rw-control-small: 28px;
  --rw-control-normal: 32px;
  --rw-control-large: 36px;
  --rw-control-icon: 16px;
  --rw-control-stroke: 1px;
  --rw-control-ring: 2px;
  --rw-font-ui: "Segoe UI", "Microsoft YaHei UI", "PingFang SC", "Noto Sans CJK SC", sans-serif;
  --rw-font-mono: "Cascadia Mono", "Consolas", "SFMono-Regular", monospace;
  --rw-font-regular: 400;
  --rw-font-strong: 600;
  --rw-font-medium: 500;
  --rw-type-note: 12px;
  --rw-type-ui: 13px;
  --rw-type-body: 14px;
  --rw-type-title: 16px;
  --rw-type-brand: 18px;
  --rw-type-menu: var(--rw-type-ui);
  --rw-leading-note: 18px;
  --rw-leading-ui: 20px;
  --rw-leading-body: 22px;
  --rw-leading-title: 24px;
  --rw-leading-brand: 24px;
  --rw-leading-menu: var(--rw-leading-ui);
  --rw-chat-sidebar: 200px;
  --rw-chat-column: 704px;
  --rw-chat-caption: 36px;
  --rw-chat-header: 40px;
  --rw-chat-composer-min: 84px;
  --rw-chat-composer-max: 150px;
  --rw-chat-user-fill: var(--rw-color-subtle);
  --rw-chat-user-radius: var(--rw-radius-soft);
  --rw-chat-nav-fill: var(--rw-color-selected);
  --rw-chat-nav-height: var(--rw-control-normal);
  --rw-chat-reply-size: var(--rw-type-body);
  --rw-chat-reply-leading: var(--rw-leading-body);
  --rw-chat-turn-gap: var(--rw-space-xl);
  --rw-chat-gutter: var(--rw-space-xxl);
  --rw-chat-input-radius: 16px;
  --rw-chat-input-border: var(--rw-color-outline);
  --rw-chat-pair-gap: var(--rw-space-md);
  --rw-chat-group-gap: var(--rw-space-sm);
  --rw-chat-bubble-pad-y: var(--rw-space-sm);
  --rw-chat-bubble-pad-x: var(--rw-space-md);
  --rw-chat-composer-pad-y: var(--rw-space-sm);
  --rw-chat-composer-pad-x: var(--rw-space-sm);
  --rw-chat-question-max: 528px;
  --rw-chat-nav-inset: var(--rw-space-sm);
  --rw-chat-nav-indent: var(--rw-space-block);
  --rw-chat-caption-inset: 14px;
  --rw-chat-caption-icon: 17px;
  --rw-chat-panel-width: 252px;
  --rw-chat-tool-icon: 18px;
  --rw-chat-composer-gap: var(--rw-space-md);
  --rw-chat-reply-weight: var(--rw-weight-body);
  --rw-weight-note: var(--rw-font-regular);
  --rw-weight-body: var(--rw-font-regular);
  --rw-weight-ui: var(--rw-font-regular);
  --rw-weight-title: var(--rw-font-medium);
  --rw-weight-control: var(--rw-font-regular);
  --rw-weight-selected: var(--rw-font-medium);
  --rw-weight-group: var(--rw-font-medium);
  --rw-weight-menu: var(--rw-font-regular);
  --rw-brand-width: 61px;
  --rw-brand-height: var(--rw-type-brand);
  --rw-brand-gap: var(--rw-space-sm);
  --rw-brand-ink: var(--rw-color-primary);
  --rw-menu-width: 46px;
  --rw-menu-inset: var(--rw-space-xs);
  --rw-menu-panel: 178px;
  --rw-menu-row: var(--rw-control-normal);
  --rw-menu-help: 212px;
}
/* Shared controls. rewire.css supplies the same tokens as the desktop app. */
:root{
  color-scheme:light;
  --ink:var(--rw-color-primary);--text:var(--rw-color-reading);--muted:var(--rw-color-secondary);--quiet:var(--rw-color-quiet);
  --paper:var(--rw-color-canvas);--rail:var(--rw-color-rail);--soft:var(--rw-color-subtle);--line:var(--rw-color-line);
  --edge:var(--rw-color-outline);--over:var(--rw-color-hover);--selected:var(--rw-color-selected);
  --xs:var(--rw-space-xs);--sm:var(--rw-space-sm);--md:var(--rw-space-md);--lg:var(--rw-space-lg);--xl:var(--rw-space-xl);--xxl:var(--rw-space-xxl);
  --row:var(--rw-radius-row);--field:var(--rw-radius-field);--panel:var(--rw-radius-soft);
  --ui:var(--rw-type-ui);--note:var(--rw-type-note);--width:1064px;--gutter:var(--rw-space-xxl);
  --bar:calc(var(--rw-control-normal) + 2 * var(--rw-space-md));
  --rule:var(--rw-control-stroke) solid var(--line);
  --elevation:0 4px 24px color-mix(in srgb,var(--rw-base-ink) 13%,transparent);
  --veil:color-mix(in srgb,var(--rw-base-ink) 18%,transparent)
}
*{box-sizing:border-box}
html{scroll-padding-top:calc(var(--bar) + var(--lg));-webkit-text-size-adjust:100%}
body{margin:0;background:var(--paper);color:var(--text);font:var(--rw-weight-body) var(--rw-type-body)/var(--rw-leading-body) var(--rw-font-ui)}
h1,h2,h3,p,dl,dd,ol,form,summary{margin:0}
h1,h2,h3{color:var(--ink);font:var(--rw-weight-title) var(--rw-type-title)/var(--rw-leading-title) var(--rw-font-ui)}
strong,b,dt{font-weight:var(--rw-weight-group);color:var(--ink)}
code{font:var(--note)/var(--rw-leading-note) var(--rw-font-mono)}
a,button,select,input,textarea{font:inherit;color:inherit}
button,select,input,textarea{background:none;border:0;margin:0;padding:0}
button,select,summary,a{cursor:pointer;-webkit-tap-highlight-color:transparent}
a{color:var(--ink);text-decoration:none}
button,#connect-help{
  display:inline-flex;justify-content:center;align-items:center;gap:var(--sm);font-size:var(--ui);
  font-weight:var(--rw-weight-control);line-height:var(--rw-leading-ui);border-radius:var(--field);white-space:nowrap
}
/* Touch browsers can keep :hover on the last control under a finger after a swipe. */
@media(hover:hover) and (pointer:fine){
  button:not(:disabled):hover,#connect-help:hover{background:var(--soft);color:var(--ink)}
  #context-confirm:hover{background:var(--rw-color-action-hover);color:var(--rw-color-inverse)}
}
button:disabled{color:var(--rw-color-soft-icon);cursor:default}
:where(html:not(.handset)) button:active:not(:disabled){background:var(--selected)}
#context-confirm{background:var(--rw-color-action);color:var(--rw-color-inverse)}
.icon-button{width:var(--rw-control-small);height:var(--rw-control-small);flex:none}
a:focus-visible,button:focus-visible,summary:focus-visible,select:focus-visible,input:focus-visible,[tabindex="0"]:focus-visible{
  outline:var(--rw-control-ring) solid var(--rw-color-focus);outline-offset:2px
}
::selection{background:var(--rw-color-selection);color:var(--ink)}
[hidden]{display:none!important}
svg:not(.art,.wordmark,.brand-icon,[width="0"]){width:var(--rw-control-icon);height:var(--rw-control-icon);flex:none;stroke:currentColor;fill:none}
.wordmark path{fill:currentColor}
.brand-icon{width:var(--rw-space-xxl);height:var(--rw-space-xxl)}
.wordmark{width:var(--rw-brand-width);height:var(--rw-brand-height)}
.room-icon{display:grid;place-items:center;flex:none;width:var(--rw-control-large);height:var(--rw-control-large);background:var(--soft);color:var(--ink);border-radius:var(--panel)}
.room-icon svg:not(.art){width:var(--xl);height:var(--xl)}
summary{list-style:none}
summary::-webkit-details-marker{display:none}
dialog{width:min(620px,calc(100% - 2 * var(--lg)));max-height:calc(100dvh - 2 * var(--xxl));padding:var(--xxl);color:var(--ink);background:var(--paper);border:none;border-radius:var(--panel);box-shadow:var(--elevation);overscroll-behavior:contain}
dialog::backdrop{background:var(--veil)}
#rw-tip{position:fixed;z-index:10;pointer-events:none;max-width:min(288px,calc(100vw - 12px));padding:5px 10px;border-radius:var(--field);background:var(--rw-color-tip);color:var(--rw-color-inverse);font:var(--rw-weight-note) var(--note)/var(--rw-leading-note) var(--rw-font-ui);box-shadow:var(--elevation);overflow-wrap:anywhere}
.sr-only{display:block;position:absolute;clip-path:inset(50%);width:1px;height:1px;overflow:hidden}
#install-help{width:min(360px,calc(100% - 2 * var(--lg)));padding:var(--lg)}
#install-help p{margin:var(--md) 0;color:var(--muted)}
#install-help a{text-decoration:underline;text-underline-offset:3px}
#install-help form{text-align:right}
#install-help button{background:var(--ink);color:var(--paper);height:var(--rw-control-large);padding-inline:var(--lg)}'
]

{ #category : 'web' }
RwHomePage class >> webResources [
    ^ self propertyAt:#webResources
]
