const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

// `YYYY-MM` to `Mon YYYY`; no date means an ongoing item.
export const fmt = (d?: string) => (d ? `${months[Number(d.slice(5)) - 1]} ${d.slice(0, 4)}` : 'Present');
