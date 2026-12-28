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
          <h3>调用队列<span id="call-count"></span></h3>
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
    <button type="button" id="group-session" role="menuitem" hidden><svg aria-hidden="true"><use href="#session-icon-folder"/></svg>移动到分组</button>
    <button type="button" id="archive-action" role="menuitem"></button>
    <p id="archive-hint" hidden>请等任务结束后再归档</p>
  </div>
  <div id="group-menu" role="menu" aria-label="分组操作" hidden>
    <button type="button" role="menuitem" data-command="session"><svg aria-hidden="true"><use href="#rw-chat"/></svg>新建会话</button>
    <button type="button" role="menuitem" data-command="create-group"><svg aria-hidden="true"><use href="#session-icon-folder"/></svg><span>新建分组</span></button>
    <button type="button" role="menuitem" data-command="project"><svg aria-hidden="true"><use href="#session-icon-layers"/></svg>新建项目</button>
    <button type="button" role="menuitem" data-command="rename-group"><svg aria-hidden="true"><use href="#rw-edit"/></svg>重命名</button>
    <button type="button" role="menuitem" data-command="move-group"><svg aria-hidden="true"><use href="#session-icon-branch"/></svg>移动分组</button>
    <button type="button" role="menuitem" data-command="dissolve-group"><svg aria-hidden="true"><use href="#session-icon-layers"/></svg>解散分组</button>
  </div>
  <dialog id="project-dialog" aria-labelledby="project-title" aria-describedby="project-host">
    <form id="project-form" autocomplete="off">
      <header><h2 id="project-title">新建项目</h2><p id="project-host"></p></header>
      <label for="project-name">项目名称</label>
      <input id="project-name" maxlength="128" spellcheck="false" placeholder="输入项目名称" required>
      <fieldset id="project-icons"><legend>项目图标</legend></fieldset>
      <label for="project-path">项目目录</label>
      <div class="project-path-bar">
        <button id="project-up" type="button" aria-label="上一级" title="上一级"><svg aria-hidden="true"><use href="#rw-chevron-up"/></svg></button>
        <input id="project-path" aria-label="目标主机上的目录" placeholder="选择目录或粘贴路径" spellcheck="false" maxlength="4096">
        <button id="project-go" type="button">前往</button>
      </div>
      <div id="project-choices" role="group" aria-label="可选目录"></div>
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
        <button type="button" id="menu-appearance" aria-haspopup="dialog" aria-controls="appearance-dialog" disabled><svg aria-hidden="true"><use href="#rw-edit"/></svg>名称和图标</button>
        <p>键盘回车换行，点发送按钮发送消息。</p>
      </div>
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
let id="",view=null,groups=[],target=null,posting=false,issue="",cycle=0,poll;
let autoChoose=true,signature="",focusPicker=false;
let direct=null;
const archiveOpen=el("archive-open"),archiveBack=el("archive-back"),restore=el("archive-restore");
const archiveMenu=el("archive-menu"),archiveAction=el("archive-action"),archiveNotice=el("archive-notice");
const pinAction=el("pin-action"),actionSheet=el("session-actions");
const appMore=el("app-more"),appMenu=el("app-menu");
let inArchive=false,menuEntry=null,undoEntry=null,noticeTimer;
function isArchived(entry=target?.entry){return entry?.archivedAt!=null}
function directory(group){return group.sessions.concat(group.archivedSessions||[])}
function movable(entry){return canWrite&&entry&&!entry.main&&!!entry.archiveBinding}
function pinnable(entry){return phone&&canWrite&&entry&&!isArchived(entry)&&!!entry.pinBinding}
function hasActions(entry,group){return movable(entry)||pinnable(entry)||grouping?.canMove(entry,group)}
function working(entry){return entry.busy||entry.waiting||entry.pending}
function showArchive(open){
  hideActions();
  if(open)direct?.leave();
  if(direct)direct.section.hidden=open;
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
  menuEntry=null;archiveMenu.hidden=true;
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
  const entry=find(button.dataset.actions)?.entry;
  const same=menuEntry?.id===entry?.id;
  hideActions();
  if(same||!hasActions(entry)||posting)return;
  menuEntry=entry;
  button.setAttribute("aria-expanded","true");
  button.parentNode.classList.add("menu-open");
  const archived=isArchived(entry);
  el("group-session").hidden=!grouping?.canMove(entry);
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
function placeMenu(menu,button,last){
  const rect=button.getBoundingClientRect(),width=menu.offsetWidth,height=menu.offsetHeight;
  menu.style.left=Math.max(6,Math.min(rect.left,innerWidth-width-6))+"px";
  menu.style.top=Math.max(6,rect.bottom+height+10>innerHeight?rect.top-height-4:rect.bottom+4)+"px";
  menuItems(menu).at(last?-1:0)?.focus({preventScroll:true});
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
function expandQueue(open){
  open=!!(open&&view?.control);
  keepBottom(()=>{
    if(open)progress.collapse();
    queue.hidden=!open;
    showCalls.setAttribute("aria-expanded",String(open));
    showCalls.setAttribute("aria-label",open?"收起调用队列":"展开调用队列");
    showCalls.dataset.tip=open?"收起调用队列":"调用队列";
    if(open)drawQueue();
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
  button.addEventListener("click",e=>{if(!dragged||!e.detail)action();dragged=false});
}
grip(showCalls,-1,()=>expandQueue(queue.hidden));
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
  if(queue.hidden||!view?.control)return;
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
const executorName=value=>value==="pi"?"Pi":"Codex";
const piLabel=id=>id.replace(/^openrouter\//,"");
const piModelName=id=>id.split("/").at(-1);
const publisher=id=>id.includes("/")?id.split("/")[0]:"其他";
function pretty(name){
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
    const cur=p.current,pi=executorOf(cur)==="pi",name=pi?piModelName(cur.model):pretty(cur.model),effort=pretty(cur.effort),fast=cur.fast?"开":"关";
    const short=pi?name:name.replace(/^GPT-/,"");
    const title=el("model-title");
    title.textContent=short;
    if(pi)delete title.dataset.short;
    else title.dataset.short=short.split(" ")[0];
    el("effort").textContent=effort;
    el("fast-divider").hidden=el("fast").hidden=pi;
    el("fast").textContent=pi?"":"Fast "+fast;
    model.classList.toggle("accelerated",cur.fast);
    model.dataset.tip=pi?"Pi，模型 "+piLabel(cur.model)+"，思考强度 "+effort:"Codex，模型 "+name+"，思考强度 "+effort+"，Fast "+fast;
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
  const kind=executorOf(d),pi=kind==="pi",switching=kind!==executorOf(p.current);
  const options=p.options.filter(o=>executorOf(o)===kind);
  const selected=options.find(item=>item.id===d.model);
  const grouped=pi&&!handset;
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
        const title=executors?executorName(choice):vendors?(choice==="openrouter"?"路由":pretty(choice)):
          pi&&models?(grouped?piModelName(choice):piLabel(choice)):pretty(choice);
        if(query&&!choice.toLowerCase().includes(query)&&!title.toLowerCase().includes(query))return;
        const button=panelButton("option-"+i,title,()=>{
          if(vendors){editor.publisher=choice;return go("models","back-options")}
          if(executors&&choice!==kind){
            if(editor.busy)return;
            editor.draft=choice===executorOf(p.current)?{...p.current}:
              {...(choice==="pi"?{executor:"pi"}:{}),model:"",effort:"high",fast:false};
            if(!editor.draft.model)return go(choice==="pi"&&!handset?"publishers":"models","back-options");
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
    if(pi&&(models||vendors)){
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
      ["models","model","模型",d.model?(pi?piLabel(d.model):pretty(d.model)):"请选择模型"],
      ["efforts","effort","思考强度",selected?pretty(d.effort):"—"]];
    for(const [key,glyph,caption,value] of rows){
      const button=panelButton(key,caption,()=>go(grouped&&key==="models"?"publishers":key,"back-options"));
      button.prepend(actionIcon(glyph));
      button.append(label("span",value),actionIcon("chevron-right","next"));
      button.title=value;
      button.disabled=!editable||(key==="efforts"&&!selected)||(key==="executors"&&(editor.busy||!hasChoice));
      body.append(button);
    }
    if(!pi){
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
  grouping?.validate();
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
      case "code":add(add(parent,"pre"),"code").textContent=t.text;break;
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
const fileIconsByExtension={pdf:"pdf",xls:"sheet",xlsx:"sheet",csv:"sheet",ods:"sheet",tsv:"sheet",ppt:"slides",pptx:"slides",odp:"slides",
    zip:"archive",tar:"archive",rar:"archive","7z":"archive",gz:"archive",jpg:"image",jpeg:"image",png:"image",gif:"image",webp:"image",
    bmp:"image",svg:"image",heic:"image",mp3:"sound",wav:"sound",m4a:"sound",flac:"sound",aac:"sound",ogg:"sound",mp4:"movie",avi:"movie",
    mov:"movie",mkv:"movie",webm:"movie",json:"code",rs:"code",go:"code",js:"code",ts:"code",py:"code",java:"code",xml:"code",sql:"code",html:"code",css:"code"};
function fileIconName(name){
  const i=name.lastIndexOf("."),ext=i<0?"":name.slice(i+1).toLowerCase();
  return Object.hasOwn(fileIconsByExtension,ext)?fileIconsByExtension[ext]:"file";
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
      icon="mic";
    }else if(p.kind==="file"){
      const name=String(p.name||"附件"),chars=Array.from(name);
      icon=fileIconName(name);
      caption=chars.length>27?chars.slice(0,17).join("")+"…"+chars.slice(-8).join(""):name;
      chip.title=name;
    }else continue;
    const title=document.createElement("bdi");
    title.textContent=caption;
    chip.append(actionIcon(icon,"sent-icon"),title);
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
function render(turns,force){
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
      rows.append(bubble("Rewire",t.answer||"没有收到文字回复。",t.state==="completed"?"":"failed",t.answeredAt,null,null,t.replyFiles));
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
// Desktop Web only. Session IDs still select the same flat directory entries.
// Only the disclosure state belongs to the browser, never names or membership.
function createSessionGroups(){
  const menu=el("group-menu"),sheet=el("group-dialog"),form=el("group-form");
  const field=el("group-name"),destinations=el("group-destinations"),save=el("group-save");
  const cancel=el("group-cancel"),message=el("group-message");
  const titles={"create-group":"新建分组","rename-group":"重命名分组","move-group":"移动分组",
    "dissolve-group":"解散分组","group-session":"移动到分组"};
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
  function draggable(button){
    button.draggable=true;
    button.setAttribute("aria-keyshortcuts","Alt+ArrowUp Alt+ArrowDown");
    button.setAttribute("aria-description","拖动排序，或按住 Alt 用上下方向键移动");
  }

  function draw(group,entries,block,sessionRow){
    const {root,nodes}=hierarchy(group),owner=hostId(group);
    for(const entry of entries)(nodes.get(group.outline.members[entry.id])||root).entries.push(entry);
    // Existing hosts without a stored order keep the original directory layout.
    function contents(node,container,depth){
      let count=node.entries.length;
      const rows=!depth&&node.entries[0]?.main?
        [node.entries[0],...node.children,...node.entries.slice(1)]:[...node.children,...node.entries];
      const children=ordered(group,node.id,rows);
      if(!depth)children.sort((a,b)=>Number(!!a.project)-Number(!!b.project));
      for(const child of children){
        if(!child.children){sessionRow(child,container,depth);continue}
        const project=child.project&&group.projects?.find(p=>p.id===child.id);
        const branch=label("div","","session-group"),head=label("div","","group-head");
        const expanded=!folded.has(child.id),toggle=label("button","","group-toggle");
        const body=label("div","","group-children"),total=label("small","","group-total");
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
        toggle.append(total);
        head.append(toggle);
        if(canWrite&&group.outline.binding){
          if(!child.project)draggable(toggle);
          const more=label("button","","group-more");
          more.type="button";more.dataset.manage=child.id;
          if(child.project){more.classList.add("project-add");more.append(actionIcon("add"))}
          more.dataset.tip=child.project?"在「"+child.name+"」新建会话或分组":"分组操作";
          more.setAttribute("aria-label",child.project?more.dataset.tip:child.name+" 的分组操作");
          more.setAttribute("aria-controls","group-menu");
          more.setAttribute("aria-haspopup","menu");more.setAttribute("aria-expanded","false");
          head.append(more);
        }
        branch.append(head,body);container.append(branch);
        body.id="branch-"+child.id;body.hidden=!expanded;
        body.setAttribute("role","group");body.setAttribute("aria-label",child.name);
        const size=contents(child,body,depth+1);
        count+=size;total.textContent=String(size);
        toggle.dataset.tip=child.name+" · "+size+" 个会话"+(project?" · "+project.path:"");
        toggle.setAttribute("aria-label",toggle.dataset.tip);
        if(!expanded&&body.querySelector("[aria-current]"))head.classList.add("has-current");
        if(!expanded&&body.querySelector(".spinner"))total.replaceChildren(actionIcon("spinner","spinner"));
        if(project)projects.files(group,project,body);
        else if(!body.childElementCount){
          const empty=label("p",canWrite?"拖入会话或点 ⋯":"暂无会话","group-empty");
          empty.style.setProperty("--level",depth+1);body.append(empty);
        }
      }
      return count;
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
    button.setAttribute("aria-expanded","false");
    if(restore)button.focus({preventScroll:true});
  }
  function showMenu(button,last=false){
    const again=popup?.button===button;
    hideMenu();hideActions();hideAppMenu();
    if(again||posting||!canWrite)return;
    const owner=button.dataset.owner||button.parentElement.dataset.machine;
    const group=find(owner)?.group,folder=button.dataset.manage||"";
    if(!group?.outline?.binding)return;
    const nested=!!folder&&!group.outline.folders.find(f=>f.id===folder)?.project;
    popup={button,owner,folder};
    button.setAttribute("aria-expanded","true");
    for(const item of menu.querySelectorAll("[data-command]")){
      const op=item.dataset.command;
      if(op==="session")item.disabled=!group.ready||!group.createBinding;
      else if(op==="project")item.hidden=!!folder;
      else if(op==="create-group")item.querySelector("span").textContent=nested?"新建子分组":"新建分组";
      else item.hidden=!nested;
    }
    menu.hidden=false;placeMenu(menu,button,last);
  }
  menu.addEventListener("keydown",e=>menuKeys(e,hideMenu));
  menu.addEventListener("click",e=>{
    const op=e.target.closest("[data-command]")?.dataset.command;
    if(!op||!popup||posting)return;
    const {owner,folder}=popup;
    hideMenu(true);
    if(op==="session"){hostPage.close();openCreate(owner,folder)}
    else if(op==="project")projects.open(owner);
    else open(op,owner,folder);
  });
  window.addEventListener("resize",()=>hideMenu());
  picker.addEventListener("scroll",()=>hideMenu(),{passive:true});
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
    if(!destinations.hidden)choices(group,current,folder);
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
    save.disabled=busy||!!problem||(naming?!name||op==="rename-group"&&name===edit.original:!dissolving&&selected===current);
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
  return {draw,canMove,canDrag,draggable,dragging:()=>!!drag,hideMenu,path,reveal,validate,finish,failed,
    isEdit:op=>op==="order-row"||Object.hasOwn(titles,op)};
}
// Project requests carry the selected machine''s binding. They never change
// the open conversation or its poll sequence. Listings live only while open.
function createProjects(){
  const dialog=el("project-dialog"),form=el("project-form"),name=el("project-name"),path=el("project-path");
  const up=el("project-up"),go=el("project-go"),choices=el("project-choices"),save=el("project-save");
  const status=el("project-message"),icons=el("project-icons"),cancel=el("project-cancel");
  const branches=new Map();
  let edit=null;
  const failure={
    "host-offline":"主机离线，上线后可重试。","project-missing":"目录不存在，或已移到其他位置。",
    "project-denied":"目录不在允许范围内，或代理没有读取权限。","project-exists":"这台主机已有同名项目，请换个名称。",
    "project-timeout":"主机未及时响应，请重试。","project-full":"这台主机的项目数已达上限。",
    "invalid-appearance":"请检查名称和图标。",restricted:"当前设备无权浏览目录。",
    reconnected:"主机连接已变化，请重新选择。",busy:"主机繁忙，请稍后重试。"
  };
  const unavailable=g=>g?.ready||g?.sessions?.some(s=>s.online)
    ?"请将目标主机的代理升级至 v0.30.0 或更高版本。":failure["host-offline"];
  for(const key of ["code","book","layers","terminal","database","globe","palette","box"]){
    const item=label("label",""),control=label("input","");
    control.type="radio";control.name="icon";control.value=key;control.checked=key==="code";
    item.title=symbols.get(key).dataset.title;
    control.setAttribute("aria-label",item.title);
    item.append(control,sessionIcon(key));icons.append(item);
  }
  async function request({owner,binding},packet){
    const ac=new AbortController(),timer=setTimeout(()=>ac.abort(),8000);
    try{
      const res=await sessionFetch({method:"POST",cache:"no-store",signal:ac.signal,
        headers:{"X-Rewire":"node-sessions","X-Rewire-View":"chat-controls-v1",
          "X-Rewire-Session":owner,"Content-Type":"application/json"},
        body:JSON.stringify({...packet,binding})});
      const data=await res.json();
      if(!res.ok||!data.ok)throw Error(failure[data.reason]||"目录请求失败，请重试。");
      if(!canWrite||data.owner!==owner||data.binding!==binding||find(owner)?.group.projectBinding!==binding)
        throw Error(failure.reconnected);
      return data;
    }catch(e){
      if(e.name==="AbortError"||e instanceof TypeError)throw Error("连接中断，请重试。");
      throw e;
    }finally{clearTimeout(timer)}
  }
  function validate(){
    if(!edit)return;
    const group=find(edit.owner)?.group,busy=edit.reading||edit.saving;
    const stale=!canWrite||edit.binding!==group?.projectBinding;
    const title=name.value.trim();
    const invalid=[...title].length>64||/[\x00-\x1f\x7f-\x9f\u2028-\u202e\u2066-\u2069]/u.test(title);
    const duplicate=group?.projects?.some(p=>p.name===title);
    status.textContent=stale?failure.reconnected:edit.error||(invalid?"名称限 1–64 个单行字符。":
      duplicate?failure["project-exists"]:"浏览当前目录和子目录，仅显示名称和类型。");
    up.disabled=!!busy||stale||!edit.page?.path;
    go.disabled=!!busy||stale;
    path.disabled=!!busy||stale;
    name.disabled=icons.disabled=cancel.disabled=!!edit.saving;
    save.disabled=!!busy||stale||invalid||!!duplicate||!title||!path.value.trim();
    save.textContent=edit.saving?"正在创建…":"创建项目";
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
  function open(owner){
    const group=find(owner)?.group;
    if(!canWrite||!group)return;
    if(!group.projectBinding){notice(unavailable(group));return}
    edit={owner,binding:group.projectBinding};
    el("project-host").textContent=agentTitle(group);
    name.value=path.value="";
    icons.querySelector("input").checked=true;
    dialog.showModal();name.focus();pick("");
  }
  up.addEventListener("click",()=>pick(edit.page.parent));
  go.addEventListener("click",()=>pick(path.value));
  path.addEventListener("keydown",e=>{
    if(e.key==="Enter"&&!e.isComposing){e.preventDefault();pick(path.value)}
  });
  form.addEventListener("input",()=>{if(edit){edit.error="";validate()}});
  cancel.addEventListener("click",()=>dialog.close());
  dialog.addEventListener("cancel",e=>{if(edit?.saving)e.preventDefault()});
  dialog.addEventListener("close",()=>{
    if(dialog.open)return;
    edit=null;choices.replaceChildren();name.value=path.value="";
  });
  form.addEventListener("submit",async e=>{
    e.preventDefault();validate();
    if(!edit||save.disabled)return;
    const draft=edit;
    draft.saving=true;draft.error="";validate();
    try{
      const {project}=await request(draft,{op:"project-create",path:path.value,
        name:name.value.trim(),icon:icons.querySelector(":checked").value});
      if(edit!==draft)return;
      const group=find(draft.owner).group;
      if(!group.projects.some(p=>p.id===project.id))group.projects.push(project);
      if(group.outline?.projectGroups&&!group.outline.folders.some(f=>f.id===project.id))
        group.outline.folders.push({id:project.id,name:project.name,parent:"",project:true});
      dialog.close();
      expand(group,project,[]);
      [...picker.querySelectorAll("[data-project]")].find(b=>b.dataset.project===project.id)?.scrollIntoView({block:"nearest"});
    }catch(e){draft.error=e.message}
    finally{draft.saving=false;validate()}
  });

  function reconcile(){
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
        const leaf=label("div","","project-leaf");
        leaf.title=kind==="file"?name:name+" · 链接或特殊文件，无法展开";
        const glyph=kind==="file"?actionIcon(fileIconName(name),"session-symbol"):sessionIcon("link");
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
  return {open,draw,files,reconcile};
}
const projects=phone?null:createProjects();
const grouping=phone?null:createSessionGroups();
// Fold the whole host, preserving all nested project and folder choices.
const foldedHosts=new Set(),hostFoldsKey="rewire.collapsedHosts.v1";
if(!phone)try{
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
  if(grouping?.dragging())return;
  const stamp=JSON.stringify([groups,id,canWrite,inArchive,!!direct?.active()]);
  if(stamp===signature)return;
  signature=stamp;
  projects?.reconcile();
  grouping?.hideMenu();
  const focused=document.activeElement?.dataset;
  // A different session can start or finish while the phone sheet is open.
  // Never carry a pending choice across a change to the selected row''s bindings.
  if(handset&&menuEntry){
    const next=find(menuEntry.id)?.entry;
    if(!hasActions(next)||next.pinBinding!==menuEntry.pinBinding||
        next.archiveBinding!==menuEntry.archiveBinding||next.name!==menuEntry.name)hideActions();
    else updateArchiveAction(next);
  }else hideActions();
  const top=picker.scrollTop,frag=document.createDocumentFragment();
  const count=groups.reduce((n,g)=>n+(g.archivedSessions?.length||0),0);
  archiveOpen.hidden=inArchive||!groups.some(g=>Array.isArray(g.archivedSessions));
  archiveBack.hidden=!inArchive;
  archiveOpen.querySelector("span").textContent=archiveBack.querySelector("span").textContent=count?String(count):"";
  el("agent-count").textContent=(inArchive?count:groups.reduce((n,g)=>n+g.sessions.length,0))+" 个会话";
  if(!groups.length)frag.append(label("p","暂无会话。连接第一台电脑后会自动显示。","directory-note"));
  else if(inArchive&&!count)frag.append(label("p","暂无已归档的会话","directory-note"));
  for(const group of groups){
    // Phone pins and desktop web row order are independent.
    const entries=inArchive?[...(group.archivedSessions||[])].sort((a,b)=>b.archivedAt-a.archivedAt)
      :phone?[...group.sessions].sort((a,b)=>(b.pinOrder||0)-(a.pinOrder||0)):group.sessions;
    if(!entries.length)continue;
    const block=document.createElement("div"),by=document.createElement("div");
    block.className="agent-block";block.setAttribute("role","group");
    const tag=agentTag(group),name=agentTitle(group);
    block.setAttribute("aria-label","代理 "+name);
    by.className="node-label"+(group.ready?"":" wait");
    by.dataset.tip="代理 "+name;
    const owner=hostId(group),link=owner?document.createElement("button"):by;
    block.dataset.machine=owner;
    // The host heading, status and creation actions are sibling buttons.
    // Folding the tree leaves the right pane and its scroll position alone.
    const fold=!phone&&!inArchive&&owner?hostDisclosure(block,owner,name):null;
    const heading=fold||link;
    heading.append(actionIcon(group.local&&!phone?"monitor":"laptop"),label("span",group.agent,"node-name"));
    if(tag)heading.append(label("small",tag,fold&&group.local?"local-tag":""));
    if(fold)by.append(fold);
    if(link!==by){
      link.type="button";link.className="host-link";link.dataset.host=owner;
      link.setAttribute("aria-label","查看主机状态 · "+name);
      link.setAttribute("aria-controls","host-dialog");
      if(fold){
        link.classList.add("host-status");
        link.dataset.tip="查看主机状态";
        link.append(actionIcon("pulse"));
      }else if(handset){
        link.setAttribute("aria-haspopup","dialog");
        link.append(actionIcon("chevron-right"));
      }
      by.append(link);
    }
    if(!inArchive&&canWrite&&owner&&(group.ready&&group.createBinding||grouping&&group.outline?.binding)){
      const menu=!!(grouping&&group.outline?.binding);
      const add=document.createElement("button");
      add.type="button";add.className="create-session";add.dataset.owner=owner;
      add.dataset.tip="在 "+name+(menu?" 新建会话、分组或项目":" 新建会话");
      add.setAttribute("aria-label",add.dataset.tip);
      add.setAttribute("aria-haspopup",menu?"menu":"dialog");add.setAttribute("aria-controls",menu?"group-menu":"appearance-dialog");
      if(menu)add.setAttribute("aria-expanded","false");
      add.append(actionIcon("add"));
      by.append(add);
    }

    block.append(by);
    function sessionRow(item,container,depth=0){
      const button=document.createElement("button");
      button.type="button";button.className="session-item";button.dataset.session=item.id;
      if(depth)button.style.setProperty("--level",depth);
      if(grouping?.canDrag(item,group))grouping.draggable(button);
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
      }else if(item.busy||item.pending)button.append(actionIcon("spinner","spinner"));
      if(handset&&item.id===id)button.append(actionIcon("check","current-check"));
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
    if(grouping&&!inArchive&&group.outline)grouping.draw(group,entries,block,sessionRow);
    else for(const item of entries)sessionRow(item,block);
    if(canWrite&&!inArchive&&!group.outline?.projectGroups)projects?.draw(group,block);
    frag.append(block);
  }
  picker.replaceChildren(frag);picker.scrollTop=top;
  const old=[...picker.querySelectorAll("button")].find(row=>focused?.actions?row.dataset.actions===focused.actions:focused?.session?row.dataset.session===focused.session:
    focused?.folder?row.dataset.folder===focused.folder:focused?.manage?row.dataset.manage===focused.manage:
    focused?.branch?row.dataset.branch===focused.branch:
    focused?.foldHost?row.dataset.foldHost===focused.foldHost:
    focused?.owner?row.dataset.owner===focused.owner:focused?.host&&row.dataset.host===focused.host);
  if(old)old.focus({preventScroll:true});
  if(focusPicker&&(groups.length||direct))focusList();
}
function focusList(){
  let item=direct?.focusTarget()||picker.querySelector(".group-head.has-current .group-toggle")||
    picker.querySelector("[aria-current]")||picker.querySelector("button[data-session]");
  item=picker.querySelector(".host-status[aria-current]")||item?.closest(".host-folded")?.querySelector(".host-fold")||
    item||direct?.section.querySelector("button");
  if(item&&item.offsetWidth){
    focusPicker=false;item.focus({preventScroll:true});item.scrollIntoView({block:"nearest"});
  }
}
const rail=el("rail-width");
function toggle(open){
  hideActions();hideAppMenu();grouping?.hideMenu();
  mobile?.close();closePanel();
  focusPicker=open;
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
  if(open)focusList();
}
function toggleRail(){
  if(singleColumn())toggle(opener.getAttribute("aria-expanded")!=="true");
  else{room.classList.toggle("collapsed");toggle(false)}
}
opener.addEventListener("click",toggleRail);
el("connect-help").addEventListener("click",()=>toggle(true));
function closePicker(){
  toggle(false);opener.focus({preventScroll:true});
}
el("picker-close").addEventListener("click",closePicker);
room.addEventListener("keydown",e=>{
  if(e.target.closest("#dm-dialog"))return;
  if(document.querySelector(".picture-viewer[open]")||appearance.open||dialog.open||el("group-dialog").open||el("project-dialog").open||e.key!=="Escape")return;
  if(!el("group-menu").hidden){e.preventDefault();grouping.hideMenu(true);return}
  if(!appMenu.hidden){e.preventDefault();hideAppMenu(true);return}
  if(menuEntry){e.preventDefault();hideActions(true);return}
  if(inArchive&&e.target.closest("#picker,#phone-home,#phone-picker")){e.preventDefault();showArchive(false);return}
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
  if(!e.target.closest(''#group-menu,[aria-controls="group-menu"]''))grouping?.hideMenu();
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
function choose(key,close=true){
  if(close)direct?.leave();
  if(!handset)hostPage.close();
  autoChoose=false;
  if(close){
    if(singleColumn())closePicker();else toggle(false);
  }
  grouping?.reveal(find(key)?.group,key);
  if(id===key&&view){drawPicker();return}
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
  if(host){direct?.leave();hostPage.show(host.dataset.host);return}
  const add=e.target.closest("button[data-owner]");
  if(add){if(add.getAttribute("aria-controls")!=="group-menu"){if(!handset)hostPage.close();openCreate(add.dataset.owner)}return}
  const button=e.target.closest("button[data-session]");
  if(button)choose(button.dataset.session);
});
function apply(data){
  const wasArchived=isArchived();
  groups=data.groups;
  // Preserve an explicit target even if it has gone offline.
  if(!id&&autoChoose){
    const preferred=(phone?null:groups.find(g=>g.local))||(groups.length===1?groups[0]:null);
    const main=preferred?.sessions.find(s=>s.main);
    if(main){choose(main.id,false);return}
    if(groups.length)autoChoose=false;
  }
  target=find(id);
  if(wasArchived&&!isArchived())grouping?.reveal(target?.group,id);
  if(!wasArchived&&isArchived()){
    media.leave();rememberDraft();
    if(editing?.id===id)appearance.close();
    mobile?.close();dismiss();closePanel();
  }
  drawPicker();
  if(home&&!id){home.show();return}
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
  }else if(pending&&view.turns){
    issue="尚未查到发送记录。重发相同内容会沿用原请求编号。";
  }
  const status=isArchived()?"已归档":!group.ready?"未就绪":view.pending?"处理中":"已就绪";
  heading(entry.name,headerAgent(group),view.control||status==="已就绪"?"":status);
  sub.dataset.tip="代理 "+name+" · "+status;
  list.setAttribute("aria-label",name+" / "+entry.name+" 的消息");
  if(view.turns)render(view.turns,fresh||received);
  if(isArchived())welcome("暂无消息","此会话已归档。");
  else welcome(group.ready?"开始新对话":"会话离线",group.ready?"":"仍可查看记录和编辑草稿，重新上线后即可发送。");
  controls();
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
  const groupingEdit=grouping?.isEdit(packet?.op);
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
        const row=[...picker.querySelectorAll("[data-session]")].find(b=>b.dataset.session===owner);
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
      grouping?.reveal(group,created.id);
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
    if(!packet)connection(false);
    if(creating&&editing){
      editing.error="尚未确认创建结果，请先核对会话列表。";
      return;
    }
    if(configuring)issue="设置保存结果暂未确认，请核对当前模型。";
    else if(styling)issue="保存结果暂未确认，请核对名称和图标。";
    else if(changing)issue="开启结果暂未确认，请查看会话末尾的分隔提示。";
    else if(cancelling)issue="取消结果暂未确认，请核对当前调用。";
    else if(controlling)issue="操作结果暂未确认，请核对会话状态。";
    else if(packet)issue="发送结果暂未确认，正在核对记录。";
    view=null;
    heading(title.textContent,"服务暂不可用，正在重试");
    el("room-status").textContent="";
    welcome("正在重连","请检查与 Rewire 服务的连接。");
    if(home&&!id)home.show(true);
  }finally{
    clearTimeout(timeout);
    if(seq===cycle){
      posting=false;controls();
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
    const scroller=button.closest("#phone-home")||button.closest("#session-list,.sheet-body,#history,#mixed-editor,#phone-steps,#queue-rows,#welcome");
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
  container.append(archiveBack,picker,archiveOpen);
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
  phonePicker.addEventListener("cancel",e=>{e.preventDefault();if(inArchive)showArchive(false);else closePicker()});
  onBackdrop(phonePicker,closePicker);
  actionSheet.append(archiveMenu);
  for(const item of [archiveMenu,pinAction,archiveAction])item.removeAttribute("role");
  const dismissActions=()=>hideActions(true);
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
    if(appearance.open&&document.activeElement===nameField){
      nameField.scrollIntoView({block:"nearest",inline:"nearest"});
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
      button.append(actionIcon(fileIconName(file.name),"sent-icon"),label("bdi",alt),label("small","下载"));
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
// Web clients only receive remote summaries for the selected call.
function createActivity(){
  const row=el("phone-progress"),toggle=el("phone-progress-toggle"),title=el("phone-headline");
  const clock=el("phone-elapsed"),steps=el("phone-steps"),latest=el("phone-latest");
  const glyph={read:"file",edit:"edit",search:"search",command:"shell",tool:"tool",note:"note",plan:"plan",context:"context",think:"brain"};
  const group={read:"读取",edit:"修改文件",search:"搜索",command:"执行命令",tool:"调用工具"};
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
    for(const link of picker.querySelectorAll("[data-host]")){
      if(link.dataset.host===page?.id)link.setAttribute("aria-current","page");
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
const progress=createActivity();
const media=createMedia();
media.box.addEventListener("keydown",sendOnEnter);
const hostPage=createHostPage();
const mobile=handset?setupPhone():null;
const home=handset?createPhoneHome():null;
if(!phone&&window.mountRewireChats){
  let position;
  direct=window.mountRewireChats({
    beforeEnter(){
      const top=list.scrollTop;
      position={id,top,pinned:list.scrollHeight-top-list.clientHeight<95};
      media.leave();rememberDraft();
    },
    enter(){
      hostPage.close();
      toggle(false);drawPicker();
    },
    leave(){
      document.title="Rewire · "+title.textContent;
      drawPicker();layout();size();
      if(position?.id===id)list.scrollTop=position.pinned?list.scrollHeight:position.top;
      position=null;
    }
  });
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
.agent-block+.agent-block{margin-top:var(--rw-chat-group-gap)}
.session-item,.node-label{font-size:var(--ui);line-height:var(--rw-leading-ui);min-height:var(--rw-chat-nav-height);gap:var(--sm);padding-inline:var(--sm);text-align:left}
.node-label{color:var(--ink);font-weight:var(--rw-weight-group)}
.node-label svg{color:var(--muted)}
.create-session{margin-left:auto;flex:none;width:var(--rw-control-small);height:var(--rw-control-small);border-radius:var(--row)}
:where(html:not(.handset)) .create-session:focus-visible{background:var(--over)}
.create-session svg{color:var(--ink)}
.node-label small,.session-item small{font-weight:var(--rw-weight-note);flex:none;font-variant-numeric:tabular-nums}
.node-name,.pick-name,#room-sub,#room-title{white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.session-item{width:100%;justify-content:flex-start;color:var(--muted);border-radius:var(--row);padding-left:var(--rw-chat-nav-indent)}
.session-item small{margin-left:auto}
/* Keep selection, keyboard focus and press feedback independent of mouse hover. */
@media(hover:hover) and (pointer:fine){
  .session-item:enabled:hover,.node-label:hover,.create-session:hover{background:var(--over)}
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
.room-head{position:relative;z-index:3;flex:none;gap:var(--sm);height:var(--rw-chat-header);margin:0 var(--rw-chat-gutter);border-bottom:var(--rule);color:var(--muted)}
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
html:not(.handset) .room:has(#picker-open[aria-expanded=false]) .conversation :is(.room-head,.sheet-head){
  margin-left:calc(var(--rw-control-small) + 2 * var(--sm))
}
.flyout{position:absolute;left:0;top:calc(100% + var(--xs));width:var(--rw-menu-panel);max-width:calc(100vw - var(--xxl));max-height:calc(100dvh - 56px - env(safe-area-inset-top));overflow:auto;overscroll-behavior:contain;padding:var(--rw-menu-inset);background:var(--paper);color:var(--ink);border:var(--rule);border-radius:var(--panel);box-shadow:var(--elevation)}
#session-list{padding-top:var(--sm)}
#rail-width{position:absolute;z-index:2;inset-block:0;left:calc(var(--rail-width,var(--rw-chat-sidebar)) - 4px);width:8px;cursor:col-resize;touch-action:none}
#rail-width::after{content:"";position:absolute;inset:0 auto 0 4px;width:1px}
#rail-width:focus-visible::after,.resizing #rail-width::after{background:var(--edge)}
.resizing{cursor:col-resize;user-select:none}
.spinner:not(.art){width:14px;height:14px;flex:none;animation:spin .85s linear infinite}
.session-item .spinner{margin-left:auto}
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
.session-more{position:absolute;right:var(--xs);width:var(--rw-control-small);height:var(--rw-control-small);border-radius:var(--row);color:var(--muted);opacity:0;pointer-events:none}
.session-more::before,.group-more::before,#app-more::before{content:"";width:3px;height:3px;border-radius:50%;background:currentColor;box-shadow:-5px 0 currentColor,5px 0 currentColor}
.session-more:is(:focus-visible,[aria-expanded=true]){color:var(--ink);background:var(--over)}
@media(hover:hover) and (pointer:fine){
  .session-row:is(:hover,:focus-within,.selected,.menu-open) .session-more{opacity:1;pointer-events:auto}
  .session-row:is(:hover,:focus-within,.selected,.menu-open) .session-item{padding-right:calc(var(--rw-control-small) + var(--sm))}
  .session-more:hover,#archive-back:hover,#archive-menu button:enabled:hover{color:var(--ink);background:var(--over)}
  #archive-undo:enabled:hover{background:none;color:inherit;text-decoration-thickness:2px}
  #archive-restore:enabled:hover{background:var(--over)}
}
@media(hover:none),(pointer:coarse){
  .session-more{opacity:1;pointer-events:auto}
  .session-row .session-item{padding-right:calc(var(--rw-control-small) + var(--sm))}
}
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
  .room-head{--host-min:44px;gap:var(--xs);margin-inline:var(--md)}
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
  .room-head{margin-inline:var(--sm);--host-min:32px}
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
.handset .current-check{margin-left:auto}
.handset :is(.spinner,small)+.current-check{margin-left:0}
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
.room:not(.viewing-host) .host-folded:has(.session-item[aria-current=true])>.node-label{background:var(--selected)}
.host-link{flex:1;min-width:0;min-height:var(--touch,var(--rw-chat-nav-height));padding-inline:var(--sm);font:inherit;justify-content:start}
.host-link.host-status{flex:0 0 var(--rw-control-small);min-height:var(--rw-control-small);justify-content:center;padding:0;border-radius:var(--row)}
.host-status:last-child{margin-right:var(--xs)}
.host-status svg{color:var(--quiet)}
.host-status:is(:hover,:focus-visible,[aria-current]) svg{color:var(--ink)}
@media(hover:hover) and (pointer:fine){
  html:not(.handset) .node-label .host-status:enabled:hover{background:var(--selected)}
}
.handset .host-link svg:last-child{width:14px;height:14px;color:var(--quiet)}
:where(html:not(.handset)) .host-link:is(:active,:focus-visible){background:var(--over)}
html:not(.handset) .node-label .create-session{margin-right:var(--xs)}
/* The disclosure arrow occupies the inset before a session or file icon. */
html:not(.handset) #session-list{container-type:inline-size;--icon-inset:calc(var(--rw-chat-nav-indent) - var(--rw-control-icon))}
.session-group,.project-tree{--step:clamp(12px,8cqi,16px)}
.tree-toggle,.group-empty,.session-group .session-item,.project-children{--indent:min(calc(var(--level) * var(--step)),max(24px,100cqi - 136px))}
html:not(.handset) .session-item,.project-leaf{padding-left:calc(var(--icon-inset) + var(--indent,0px))}
.group-head,.project-row{position:relative;display:flex;align-items:center;border-radius:var(--row)}
.tree-toggle{justify-content:flex-start;width:100%;min-width:0;gap:var(--xs);padding:0 var(--sm) 0 var(--indent);min-height:var(--rw-chat-nav-height);font-weight:var(--rw-weight-group);color:var(--ink);border-radius:var(--row)}
.tree-toggle .tree-arrow{margin-right:calc(-1 * var(--xs));color:var(--muted)}
.tree-toggle .session-symbol{color:var(--muted);margin-right:calc(var(--sm) - var(--xs))}
.group-total{font-size:var(--note);color:var(--quiet);margin-left:auto;min-width:16px;text-align:center;font-variant-numeric:tabular-nums;font-weight:var(--rw-weight-ui)}
.group-head.has-current{background:var(--selected)}
.group-more{position:absolute;right:var(--xs);top:50%;transform:translateY(-50%);width:var(--rw-control-small);height:var(--rw-control-small);color:var(--muted);opacity:0;pointer-events:none;border-radius:var(--row)}
.group-head:has(.group-more):is(:hover,:focus-within,:has(.group-more[aria-expanded=true])) .group-total{visibility:hidden}
.group-head:is(:hover,:focus-within) .group-more,.group-more[aria-expanded=true]{opacity:1;pointer-events:auto}
.project-head .project-add{opacity:1;pointer-events:auto}
.project-head .project-add::before{display:none}
.project-add svg{width:var(--rw-control-icon);height:var(--rw-control-icon)}
.project-head:has(.project-add) .group-total{visibility:hidden}
.group-head:has(.group-more):hover,.group-head:has(.group-more[aria-expanded=true]){background:var(--over)}
.group-empty{font-size:var(--note);color:var(--quiet);padding:var(--xs) 0 var(--sm) calc(var(--lg) + var(--indent))}
#session-list button[draggable=true]{cursor:grab;user-select:none}
#session-list button[draggable=true]:active{cursor:grabbing}
#session-list .drag-source{opacity:.45}
#session-list.sorting :is(.group-more,.session-more){visibility:hidden}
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
@media(hover:none),(pointer:coarse){
  .group-head:has(.group-more) .group-total{visibility:hidden}
  .group-more{opacity:1;pointer-events:auto}
}
#group-menu [data-command=rename-group]{margin-top:var(--xs)}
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
.viewing-host .node-label:has([aria-current]){background:var(--selected)}
.viewing-host .session-item[aria-current=true]:not(:hover){background:none;color:var(--muted);font-weight:var(--rw-weight-ui)}
.handset .create-session{width:var(--touch);height:var(--touch)}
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
.handset #archive-menu{position:static;box-shadow:none;border:0;max-height:none;padding:var(--xs) 0}
.handset #archive-menu button{min-height:48px;gap:var(--md);font-size:15px}
.handset #archive-menu svg{width:19px;height:19px}
#session-actions-title{grid-column:2;white-space:nowrap;text-overflow:ellipsis;overflow:hidden;text-align:center;outline:none}
.handset #caption{height:48px;gap:var(--xs);background:var(--paper);padding:0 var(--xs);border-bottom:var(--rule)}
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
.handset:has(:is(#host-dialog,#appearance-dialog,#session-actions)[open]) :is(#phone-picker #session-list,#phone-sheet .sheet-body){
  overflow:hidden
}
.handset dialog[open],.handset dialog[open] :is(.sheet-body,#session-list,#archive-menu){overscroll-behavior:none}
.handset dialog::backdrop{touch-action:pinch-zoom}

/* The session picker shares the bottom edge, insets and backdrop of model settings. */
#phone-sheet[open],#phone-picker[open],#session-actions[open],.handset #host-dialog[open],.handset #appearance-dialog[open]{
  display:flex;flex-direction:column;position:fixed;inset:auto 0 max(0px,calc(100% - var(--phone-top) - var(--phone-height)));
  width:min(100%,540px);max-width:100%;max-height:calc(var(--phone-height) - env(safe-area-inset-top) - 12px);
  box-sizing:border-box;margin:0 auto;overflow:hidden;padding:0 max(var(--md),env(safe-area-inset-right)) max(var(--md),env(safe-area-inset-bottom)) max(var(--md),env(safe-area-inset-left));
  border-radius:22px 22px 0 0;box-shadow:0 -6px 30px #0001
}
#phone-sheet::backdrop,#phone-picker::backdrop,#session-actions::backdrop,#host-dialog::backdrop,.handset #appearance-dialog::backdrop{background:rgba(0,0,0,.28)}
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
#home-directory .create-session,#home-directory .session-more{margin-right:-9px}
#home-directory #archive-open{margin-top:12px;padding-inline:0}
#home-directory #archive-back{padding-inline:0}
#home-directory .create-session svg{width:18px;height:18px}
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
#project-dialog{width:min(440px,calc(100% - var(--xxl)));padding:var(--xl);font-size:var(--ui)}
#project-form{min-width:0;display:flex;flex-direction:column;gap:var(--sm)}
#project-form h2{font-size:var(--rw-type-body);font-weight:var(--rw-weight-group)}
#project-host{color:var(--muted);font-size:var(--ui);margin-top:var(--xs);overflow-wrap:anywhere}
#project-form>label,#project-icons legend{margin-top:var(--sm);font-size:var(--note);color:var(--muted)}
#project-form input:not([type=radio]){min-width:0;padding:var(--sm) var(--md);font-size:var(--ui);border:1px solid var(--edge);border-radius:var(--field);color:var(--ink)}
#project-icons{display:flex;align-items:center;flex-wrap:wrap;gap:var(--xs);border:0;padding:0;margin:var(--sm) 0 0;min-width:0}
#project-icons legend{padding:0;margin-bottom:var(--sm)}
#project-icons label{position:relative;display:grid;place-items:center;flex:1;min-width:28px;height:var(--rw-control-normal);border-radius:var(--row);color:var(--muted);cursor:pointer}
#project-icons input{position:absolute;width:1px;height:1px;opacity:0}
#project-icons label:hover{background:var(--over)}
#project-icons label:has(:checked){background:var(--selected);color:var(--ink);box-shadow:inset 0 0 0 1px var(--edge)}
#project-icons label:has(:focus-visible){outline:2px solid var(--rw-color-focus)}
.project-path-bar,#project-form footer{display:flex;align-items:center;gap:var(--sm)}
#project-path{flex:1}
.project-path-bar button,#project-form footer button{height:var(--rw-control-normal);border:var(--rule);padding-inline:var(--md)}
#project-up{width:var(--rw-control-normal);padding-inline:0}
#project-choices{height:clamp(85px,25dvh,184px);overflow:auto;overscroll-behavior:contain;scrollbar-width:thin;border:var(--rule);border-radius:var(--field);padding:var(--xs)}
#project-choices button{width:100%;height:var(--rw-control-normal);justify-content:flex-start;min-width:0;padding-inline:var(--sm);border-radius:var(--row)}
#project-choices button svg:last-child{margin-left:auto;width:12px}
#project-choices svg{color:var(--muted)}
#project-dialog .session-symbol,.project-tree .session-symbol{width:var(--rw-control-icon);height:var(--rw-control-icon);flex:none}
#project-choices p,#project-message{color:var(--muted);font-size:var(--note);line-height:var(--rw-leading-ui);overflow-wrap:anywhere}
#project-choices p{padding:var(--md)}
#project-form footer{justify-content:flex-end;margin-top:var(--sm)}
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
}'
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
<symbol id="mark" viewBox="0 0 128 128"><image width="128" height="128" href="data:image/png;base64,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"/></symbol>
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
    if(event?.type==="scroll"&&event.target.id==="history"&&anchor?.matches(".host-fold,.host-status"))return;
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
